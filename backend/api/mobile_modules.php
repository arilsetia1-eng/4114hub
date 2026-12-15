<?php
/* GENETIC 4114 Mobile module endpoints. Loaded after authenticated $u/$memberId. */
if (!isset($pdo, $u, $memberId, $action, $method, $body)) { return; }
$role = strtolower((string)($u['role'] ?? 'member'));
$isAdmin = in_array($role, ['superadmin','super_admin','admin','manager'], true);
$isSuperAdmin = in_array($role, ['superadmin','super_admin'], true);
$needMember = static function() use ($memberId): void {
    if ((int)$memberId <= 0) api_json(403, ['success'=>false,'message'=>'Akun belum terhubung ke profil anggota. Hubungi administrator.']);
};
$cleanText = static function($v, int $max=5000): string {
    $s = trim((string)$v);
    if (mb_strlen($s) > $max) $s = mb_substr($s, 0, $max);
    return $s;
};

// MY CIRCLE: member-led circles; member records remain in the existing members table.
if ($action === 'circles' && $method === 'GET') {
    $needMember();
    $q=$pdo->prepare("SELECT c.*, cm.role AS my_role, cm.status AS membership_status,
        (SELECT COUNT(*) FROM g4114_mobile_circle_members x WHERE x.circle_id=c.id AND x.status='active') AS member_count
        FROM g4114_mobile_circles c LEFT JOIN g4114_mobile_circle_members cm ON cm.circle_id=c.id AND cm.member_id=?
        WHERE c.status='active' AND (c.visibility='public' OR cm.member_id IS NOT NULL) ORDER BY c.created_at DESC LIMIT 200");
    $q->execute([$memberId]); api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'circle_create' && $method === 'POST') {
    $needMember(); $name=$cleanText($body['name']??'',100); $desc=$cleanText($body['description']??'',1000);
    $visibility=($body['visibility']??'private')==='public'?'public':'private';
    if ($name==='') api_json(422,['success'=>false,'message'=>'Nama Circle wajib diisi.']);
    $pdo->beginTransaction();
    try {
        $q=$pdo->prepare("INSERT INTO g4114_mobile_circles(owner_member_id,name,description,visibility,status,created_at,updated_at) VALUES(?,?,?,?, 'active',NOW(),NOW())");
        $q->execute([$memberId,$name,$desc,$visibility]); $id=(int)$pdo->lastInsertId();
        $q=$pdo->prepare("INSERT INTO g4114_mobile_circle_members(circle_id,member_id,role,status,joined_at) VALUES(?,?,'owner','active',NOW())"); $q->execute([$id,$memberId]);
        $pdo->commit(); api_json(201,['success'=>true,'message'=>'Circle berhasil dibuat.','circle_id'=>$id]);
    } catch(Throwable $e) { if($pdo->inTransaction())$pdo->rollBack(); throw $e; }
}
if ($action === 'circle_join' && $method === 'POST') {
    $needMember(); $id=(int)($body['circle_id']??0); if($id<1)api_json(422,['success'=>false,'message'=>'Circle tidak valid.']);
    $q=$pdo->prepare("SELECT id,visibility FROM g4114_mobile_circles WHERE id=? AND status='active'");$q->execute([$id]);$circle=$q->fetch(PDO::FETCH_ASSOC);
    if(!$circle)api_json(404,['success'=>false,'message'=>'Circle tidak ditemukan.']);
    $status=$circle['visibility']==='public'?'active':'pending';
    $q=$pdo->prepare("INSERT INTO g4114_mobile_circle_members(circle_id,member_id,role,status,joined_at) VALUES(?,?,'member',?,NOW()) ON DUPLICATE KEY UPDATE status=IF(status='active','active',VALUES(status))");$q->execute([$id,$memberId,$status]);
    api_json(200,['success'=>true,'message'=>$status==='active'?'Berhasil bergabung.':'Permintaan bergabung dikirim.','status'=>$status]);
}
if ($action === 'circle_members' && $method === 'GET') {
    $needMember(); $id=(int)($_GET['circle_id']??0);
    $q=$pdo->prepare("SELECT role,status FROM g4114_mobile_circle_members WHERE circle_id=? AND member_id=?");$q->execute([$id,$memberId]);$mine=$q->fetch(PDO::FETCH_ASSOC);
    if(!$mine && !$isAdmin)api_json(403,['success'=>false,'message'=>'Akses Circle ditolak.']);
    $q=$pdo->prepare("SELECT cm.member_id,cm.role,cm.status,cm.joined_at,m.full_name,m.member_code FROM g4114_mobile_circle_members cm JOIN members m ON m.id=cm.member_id WHERE cm.circle_id=? ORDER BY cm.joined_at");$q->execute([$id]);api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}

// MY SPACE: community feed and comments.
if ($action === 'space_feed' && $method === 'GET') {
    $needMember(); $type=trim((string)($_GET['type']??''));
    $sql="SELECT p.id,CASE WHEN p.is_anonymous=1 THEN NULL ELSE p.member_id END AS member_id,p.post_type,p.body,p.is_anonymous,p.created_at,
        CASE WHEN p.is_anonymous=1 THEN 'Anonim' ELSE COALESCE(m.full_name,'Anggota') END AS display_name,
        (SELECT COUNT(*) FROM g4114_mobile_space_comments c WHERE c.post_id=p.id) AS comment_count,
        (SELECT COUNT(*) FROM g4114_mobile_space_reactions r WHERE r.post_id=p.id) AS reaction_count,
        EXISTS(SELECT 1 FROM g4114_mobile_space_reactions r2 WHERE r2.post_id=p.id AND r2.member_id=?) AS reacted_by_me
        FROM g4114_mobile_space_posts p LEFT JOIN members m ON m.id=p.member_id WHERE p.status='published'";
    $args=[$memberId]; if(in_array($type,['story','question','prayer'],true)){ $sql.=' AND p.post_type=?';$args[]=$type; }
    $sql.=' ORDER BY p.created_at DESC LIMIT 100';$q=$pdo->prepare($sql);$q->execute($args);api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'space_post' && $method === 'POST') {
    $needMember();$bodyText=$cleanText($body['body']??'',4000);$type=(string)($body['post_type']??'story');$anon=!empty($body['is_anonymous'])?1:0;
    if($bodyText==='')api_json(422,['success'=>false,'message'=>'Isi cerita atau pertanyaan wajib diisi.']);
    if(!in_array($type,['story','question','prayer'],true))$type='story';
    $q=$pdo->prepare("INSERT INTO g4114_mobile_space_posts(member_id,post_type,body,is_anonymous,status,created_at) VALUES(?,?,?,?, 'published',NOW())");$q->execute([$memberId,$type,$bodyText,$anon]);
    api_json(201,['success'=>true,'post_id'=>(int)$pdo->lastInsertId(),'message'=>'Kiriman berhasil diterbitkan.']);
}
if ($action === 'space_comment' && $method === 'POST') {
    $needMember();$post=(int)($body['post_id']??0);$text=$cleanText($body['body']??'',2000);if($post<1||$text==='')api_json(422,['success'=>false,'message'=>'Komentar tidak boleh kosong.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_space_comments(post_id,member_id,body,created_at) SELECT id,?,?,NOW() FROM g4114_mobile_space_posts WHERE id=? AND status='published'");$q->execute([$memberId,$text,$post]);
    if(!$q->rowCount())api_json(404,['success'=>false,'message'=>'Kiriman tidak ditemukan.']);api_json(201,['success'=>true,'message'=>'Komentar terkirim.']);
}

if ($action === 'space_react' && $method === 'POST') {
    $needMember();$post=(int)($body['post_id']??0);if($post<1)api_json(422,['success'=>false,'message'=>'Kiriman tidak valid.']);
    $q=$pdo->prepare("SELECT id FROM g4114_mobile_space_posts WHERE id=? AND status='published'");$q->execute([$post]);if(!$q->fetchColumn())api_json(404,['success'=>false,'message'=>'Kiriman tidak ditemukan.']);
    $q=$pdo->prepare("SELECT id FROM g4114_mobile_space_reactions WHERE post_id=? AND member_id=?");$q->execute([$post,$memberId]);$existing=$q->fetchColumn();
    if($existing){$q=$pdo->prepare("DELETE FROM g4114_mobile_space_reactions WHERE id=?");$q->execute([$existing]);$reacted=false;}else{$q=$pdo->prepare("INSERT INTO g4114_mobile_space_reactions(post_id,member_id,reaction,created_at) VALUES(?,?,'support',NOW())");$q->execute([$post,$memberId]);$reacted=true;}
    api_json(200,['success'=>true,'reacted'=>$reacted,'message'=>$reacted?'Dukungan diberikan.':'Dukungan dibatalkan.']);
}

// DAILY PULSE: one check-in per member per day, editable on the same day.
if ($action === 'daily_pulse' && $method === 'GET') {
    $needMember();$q=$pdo->prepare("SELECT mood,note,created_at FROM g4114_mobile_daily_pulse WHERE member_id=? AND created_at>=DATE_SUB(NOW(),INTERVAL 7 DAY) ORDER BY created_at DESC");$q->execute([$memberId]);api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'daily_pulse' && $method === 'POST') {
    $needMember();$mood=(string)($body['mood']??'');$note=$cleanText($body['note']??'',1000);if(!in_array($mood,['Baik','Biasa','Berat','Butuh Dukungan'],true))api_json(422,['success'=>false,'message'=>'Pilihan kondisi tidak valid.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_daily_pulse(member_id,pulse_date,mood,note,created_at) VALUES(?,CURDATE(),?,?,NOW()) ON DUPLICATE KEY UPDATE mood=VALUES(mood),note=VALUES(note),created_at=NOW()");$q->execute([$memberId,$mood,$note]);api_json(200,['success'=>true,'message'=>'Daily Pulse tersimpan.']);
}

// CARE: confidential requests. Only assigned care staff/admin may read requests.
if ($action === 'care_request' && $method === 'POST') {
    $needMember();$category=$cleanText($body['category']??'Lainnya',80);$description=$cleanText($body['description']??'',4000);$urgency=(string)($body['urgency']??'normal');$anonymous=!empty($body['anonymous'])?1:0;
    if($description==='')api_json(422,['success'=>false,'message'=>'Ceritakan kebutuhan bantuan secara singkat.']);if(!in_array($urgency,['normal','urgent','emergency'],true))$urgency='normal';
    $q=$pdo->prepare("INSERT INTO g4114_mobile_care_requests(member_id,category,description,urgency,is_anonymous,status,created_at) VALUES(?,?,?,?,?,'open',NOW())");$q->execute([$memberId,$category,$description,$urgency,$anonymous]);api_json(201,['success'=>true,'request_id'=>(int)$pdo->lastInsertId(),'message'=>'Permintaan bantuan diterima. Jika dalam bahaya langsung, hubungi layanan darurat setempat sekarang.']);
}
if ($action === 'care_requests' && $method === 'GET') {
    if($isAdmin){$q=$pdo->prepare("SELECT r.id,CASE WHEN r.is_anonymous=1 AND ?=0 THEN NULL ELSE r.member_id END AS member_id,r.category,r.description,r.urgency,r.is_anonymous,r.status,r.created_at,CASE WHEN r.is_anonymous=1 THEN 'Anonim' ELSE m.full_name END AS full_name,CASE WHEN r.is_anonymous=1 THEN NULL ELSE m.phone END AS phone FROM g4114_mobile_care_requests r LEFT JOIN members m ON m.id=r.member_id ORDER BY FIELD(r.urgency,'emergency','urgent','normal'),r.created_at DESC LIMIT 200");$q->execute([$isSuperAdmin?1:0]);}
    else{$needMember();$q=$pdo->prepare("SELECT id,category,description,urgency,status,created_at FROM g4114_mobile_care_requests WHERE member_id=? ORDER BY created_at DESC LIMIT 100");$q->execute([$memberId]);}
    api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}

// GENI/TICO conversation storage. AI responses are provided by a separately configured AI provider service.
if ($action === 'mentor_thread' && $method === 'GET') {
    $needMember();$type=(string)($_GET['mentor_type']??'geni');if(!in_array($type,['geni','tico','human'],true))$type='geni';
    $q=$pdo->prepare("SELECT id,mentor_type,status,created_at FROM g4114_mobile_mentor_threads WHERE member_id=? AND mentor_type=? ORDER BY id DESC LIMIT 1");$q->execute([$memberId,$type]);$thread=$q->fetch(PDO::FETCH_ASSOC);
    if(!$thread){$q=$pdo->prepare("INSERT INTO g4114_mobile_mentor_threads(member_id,mentor_type,status,created_at) VALUES(?,?,'open',NOW())");$q->execute([$memberId,$type]);$thread=['id'=>(int)$pdo->lastInsertId(),'mentor_type'=>$type,'status'=>'open'];}
    api_json(200,['success'=>true,'thread'=>$thread]);
}
if ($action === 'mentor_messages' && $method === 'GET') {
    $needMember();$thread=(int)($_GET['thread_id']??0);$q=$pdo->prepare("SELECT t.id FROM g4114_mobile_mentor_threads t WHERE t.id=? AND (t.member_id=? OR ?=1)");$q->execute([$thread,$memberId,$isAdmin?1:0]);if(!$q->fetchColumn())api_json(403,['success'=>false,'message'=>'Percakapan tidak ditemukan atau akses ditolak.']);
    $q=$pdo->prepare("SELECT id,sender_type,body,created_at FROM g4114_mobile_mentor_messages WHERE thread_id=? ORDER BY id ASC LIMIT 300");$q->execute([$thread]);api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'mentor_messages' && $method === 'POST') {
    $needMember();$thread=(int)($body['thread_id']??0);$text=$cleanText($body['body']??'',4000);if($text==='')api_json(422,['success'=>false,'message'=>'Pesan tidak boleh kosong.']);
    $q=$pdo->prepare("SELECT id FROM g4114_mobile_mentor_threads WHERE id=? AND member_id=? AND status='open'");$q->execute([$thread,$memberId]);if(!$q->fetchColumn())api_json(403,['success'=>false,'message'=>'Percakapan tidak tersedia.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_mentor_messages(thread_id,sender_type,sender_member_id,body,created_at) VALUES(?,'member',?,?,NOW())");
    $q->execute([$thread,$memberId,$text]); $memberMessageId=(int)$pdo->lastInsertId();
    $cfg=__DIR__.'/ai_config.php'; if(is_file($cfg)) require_once $cfg;
    $aiUrl=defined('GENI_AI_API_URL')?GENI_AI_API_URL:''; $aiKey=defined('GENI_AI_API_KEY')?GENI_AI_API_KEY:''; $aiModel=defined('GENI_AI_MODEL')?GENI_AI_MODEL:'';
    if($aiUrl===''||$aiKey===''||$aiModel===''||!function_exists('curl_init')) api_json(200,['success'=>true,'ai_ready'=>false,'message_id'=>$memberMessageId,'message'=>'Pesan tersimpan. Balasan AI belum aktif karena konfigurasi server belum lengkap.']);
    $q=$pdo->prepare("SELECT mentor_type FROM g4114_mobile_mentor_threads WHERE id=? AND member_id=?");$q->execute([$thread,$memberId]);$mentorType=(string)$q->fetchColumn();
    $q=$pdo->prepare("SELECT sender_type,body FROM g4114_mobile_mentor_messages WHERE thread_id=? ORDER BY id DESC LIMIT 16");$q->execute([$thread]);$history=array_reverse($q->fetchAll(PDO::FETCH_ASSOC));
    $isTico=$mentorType==='tico'; $sender=$isTico?'tico':'geni';
    $system=$isTico
      ? "Kamu TICO, virtual mentor pria GENETIC 4114. Ramah, suportif, jelas, membantu pengguna menyusun tujuan dan langkah realistis. Jawab natural dalam Bahasa Indonesia. Kamu AI, bukan manusia, psikolog, dokter, atau konselor. Jangan mendiagnosis. Untuk bahaya langsung atau risiko menyakiti diri/orang lain, arahkan segera menghubungi orang tepercaya, Tim Care manusia, dan layanan darurat setempat. Untuk kebutuhan klinis, sarankan psikolog profesional terverifikasi."
      : "Kamu GENI, virtual mentor perempuan GENETIC 4114. Hangat, empatik, sabar, tidak menghakimi, dan mendengarkan. Jawab natural dalam Bahasa Indonesia. Kamu AI, bukan manusia, psikolog, dokter, atau konselor. Jangan mendiagnosis. Untuk bahaya langsung atau risiko menyakiti diri/orang lain, arahkan segera menghubungi orang tepercaya, Tim Care manusia, dan layanan darurat setempat. Untuk kebutuhan klinis, sarankan psikolog profesional terverifikasi.";
    $messages=[['role'=>'system','content'=>$system]];
    foreach($history as $h){$messages[]=['role'=>$h['sender_type']==='member'?'user':'assistant','content'=>(string)$h['body']];}
    $payload=json_encode(['model'=>$aiModel,'messages'=>$messages,'temperature'=>0.7,'max_tokens'=>500],JSON_UNESCAPED_UNICODE);
    $ch=curl_init($aiUrl);curl_setopt_array($ch,[CURLOPT_POST=>true,CURLOPT_RETURNTRANSFER=>true,CURLOPT_HTTPHEADER=>['Content-Type: application/json','Authorization: Bearer '.$aiKey],CURLOPT_POSTFIELDS=>$payload,CURLOPT_CONNECTTIMEOUT=>10,CURLOPT_TIMEOUT=>35]);
    $raw=curl_exec($ch);$http=(int)curl_getinfo($ch,CURLINFO_HTTP_CODE);$curlError=curl_error($ch);curl_close($ch);
    $decoded=is_string($raw)?json_decode($raw,true):null;$reply=trim((string)($decoded['choices'][0]['message']['content']??''));
    if($http<200||$http>=300||$reply===''){error_log('GENI/TICO provider error HTTP='.$http.' CURL='.$curlError.' BODY='.substr((string)$raw,0,800));api_json(200,['success'=>true,'ai_ready'=>false,'message_id'=>$memberMessageId,'message'=>'Pesan tersimpan, tetapi GENI/TICO belum berhasil membalas. Silakan coba lagi nanti.']);}
    $q=$pdo->prepare("INSERT INTO g4114_mobile_mentor_messages(thread_id,sender_type,body,created_at) VALUES(?,?,?,NOW())");$q->execute([$thread,$sender,$reply]);
    api_json(200,['success'=>true,'ai_ready'=>true,'message_id'=>$memberMessageId,'reply'=>$reply,'mentor'=>$isTico?'TICO':'GENI','message'=>'Pesan dan balasan tersimpan.']);
}

// PROFESSIONAL PSYCHOLOGIST directory and booking requests.
if ($action === 'psychologists' && $method === 'GET') {
    $q=$pdo->query("SELECT id,display_name,specialties,credentials,license_number,bio,consultation_mode FROM g4114_mobile_psychologists WHERE verified_at IS NOT NULL AND status='active' ORDER BY display_name");api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'psychologist_booking' && $method === 'POST') {
    $needMember();$pid=(int)($body['psychologist_id']??0);$preferred=$cleanText($body['preferred_at']??'',40);$mode=(string)($body['mode']??'online');$reason=$cleanText($body['reason']??'',2000);
    if($pid<1||$preferred===''||!in_array($mode,['online','in_person'],true))api_json(422,['success'=>false,'message'=>'Lengkapi psikolog, waktu pilihan, dan metode konsultasi.']);
    $q=$pdo->prepare("SELECT id FROM g4114_mobile_psychologists WHERE id=? AND verified_at IS NOT NULL AND status='active'");$q->execute([$pid]);if(!$q->fetchColumn())api_json(404,['success'=>false,'message'=>'Psikolog tidak tersedia atau belum terverifikasi.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_psychologist_bookings(member_id,psychologist_id,preferred_at,mode,reason,status,created_at) VALUES(?,?,?,?,?,'requested',NOW())");$q->execute([$memberId,$pid,$preferred,$mode,$reason]);api_json(201,['success'=>true,'booking_id'=>(int)$pdo->lastInsertId(),'message'=>'Permintaan konsultasi dikirim. Tim akan mengonfirmasi jadwal.']);
}

if ($action === 'circle_messages' && $method === 'GET') {
    $needMember(); $circle=(int)($_GET['circle_id']??0);
    $q=$pdo->prepare("SELECT id FROM g4114_mobile_circle_members WHERE circle_id=? AND member_id=? AND status='active'");$q->execute([$circle,$memberId]);
    if(!$q->fetchColumn() && !$isAdmin)api_json(403,['success'=>false,'message'=>'Kamu belum menjadi anggota aktif Circle ini.']);
    $q=$pdo->prepare("SELECT cm.id,cm.member_id,cm.body,cm.created_at,m.full_name FROM g4114_mobile_circle_messages cm LEFT JOIN members m ON m.id=cm.member_id WHERE cm.circle_id=? ORDER BY cm.id DESC LIMIT 200");$q->execute([$circle]);api_json(200,['success'=>true,'items'=>array_reverse($q->fetchAll(PDO::FETCH_ASSOC))]);
}
if ($action === 'circle_messages' && $method === 'POST') {
    $needMember();$circle=(int)($body['circle_id']??0);$text=$cleanText($body['body']??'',3000);
    if($text==='')api_json(422,['success'=>false,'message'=>'Pesan tidak boleh kosong.']);
    $q=$pdo->prepare("SELECT id FROM g4114_mobile_circle_members WHERE circle_id=? AND member_id=? AND status='active'");$q->execute([$circle,$memberId]);if(!$q->fetchColumn())api_json(403,['success'=>false,'message'=>'Hanya anggota aktif yang dapat mengirim pesan.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_circle_messages(circle_id,member_id,body,created_at) VALUES(?,?,?,NOW())");$q->execute([$circle,$memberId,$text]);api_json(201,['success'=>true,'message_id'=>(int)$pdo->lastInsertId(),'message'=>'Pesan terkirim.']);
}

// Superadmin monitoring of all Circle conversations, with access audit trail.
if ($action === 'admin_circle_messages' && $method === 'GET') {
    if(!$isSuperAdmin)api_json(403,['success'=>false,'message'=>'Monitoring seluruh percakapan Circle hanya untuk Superadmin.']);$circle=(int)($_GET['circle_id']??0);
    $q=$pdo->prepare("SELECT m.id,m.circle_id,m.member_id,m.body,m.created_at,mem.full_name FROM g4114_mobile_circle_messages m LEFT JOIN members mem ON mem.id=m.member_id WHERE (?=0 OR m.circle_id=?) ORDER BY m.created_at DESC LIMIT 300");$q->execute([$circle,$circle]);$items=$q->fetchAll(PDO::FETCH_ASSOC);
    $log=$pdo->prepare("INSERT INTO g4114_mobile_audit_logs(actor_user_id,action,object_type,object_id,created_at) VALUES(?, 'view_circle_messages','circle',?,NOW())");$log->execute([(int)$u['id'],$circle]);api_json(200,['success'=>true,'items'=>$items,'notice'=>'Percakapan dapat diakses administrator sesuai kebijakan monitoring yang diberitahukan kepada anggota.']);
}

// MEMBER AVATAR PROFILE
if ($action === 'avatar_profile' && $method === 'GET') {
    $needMember();
    $q=$pdo->prepare("SELECT avatar_style,avatar_gender,avatar_skin,avatar_hair,avatar_outfit,updated_at FROM g4114_mobile_member_profiles WHERE member_id=?");
    $q->execute([$memberId]); $profile=$q->fetch(PDO::FETCH_ASSOC) ?: ['avatar_style'=>'3d','avatar_gender'=>'neutral','avatar_skin'=>'medium','avatar_hair'=>'default','avatar_outfit'=>'default'];
    api_json(200,['success'=>true,'profile'=>$profile]);
}
if ($action === 'avatar_profile' && $method === 'POST') {
    $needMember();
    $allowed=['avatar_style'=>['3d','illustration'],'avatar_gender'=>['female','male','neutral'],'avatar_skin'=>['light','medium','tan','dark'],'avatar_hair'=>['default','short','long','curly','hijab'],'avatar_outfit'=>['default','casual','formal','ministry']];
    $values=[]; foreach($allowed as $key=>$choices){$v=(string)($body[$key]??'');if(!in_array($v,$choices,true))api_json(422,['success'=>false,'message'=>'Pilihan avatar tidak valid: '.$key]);$values[]=$v;}
    $q=$pdo->prepare("INSERT INTO g4114_mobile_member_profiles(member_id,avatar_style,avatar_gender,avatar_skin,avatar_hair,avatar_outfit,updated_at) VALUES(?,?,?,?,?,?,NOW()) ON DUPLICATE KEY UPDATE avatar_style=VALUES(avatar_style),avatar_gender=VALUES(avatar_gender),avatar_skin=VALUES(avatar_skin),avatar_hair=VALUES(avatar_hair),avatar_outfit=VALUES(avatar_outfit),updated_at=NOW()");
    $q->execute(array_merge([$memberId],$values)); api_json(200,['success'=>true,'message'=>'Avatar tersimpan.']);
}

// JOURNEY: progress indicators are derived from actual HUB activities, not a fake XP counter.
if ($action === 'member_journey' && $method === 'GET') {
    $needMember();
    $counts=['circles'=>0,'posts'=>0,'learning'=>0,'ministry'=>0,'impact'=>0];
    foreach(['circles'=>'SELECT COUNT(*) FROM g4114_mobile_circle_members WHERE member_id=? AND status=\'active\'','posts'=>'SELECT COUNT(*) FROM g4114_mobile_space_posts WHERE member_id=? AND status=\'published\'','impact'=>'SELECT COUNT(*) FROM g4114_mobile_impact_projects WHERE member_id=?'] as $key=>$sql){try{$q=$pdo->prepare($sql);$q->execute([$memberId]);$counts[$key]=(int)$q->fetchColumn();}catch(Throwable $e){}}
    try{$q=$pdo->prepare("SELECT COUNT(*) FROM g4114_learning_assignments WHERE member_id=?");$q->execute([$memberId]);$counts['learning']=(int)$q->fetchColumn();}catch(Throwable $e){}
    try{$q=$pdo->prepare("SELECT COUNT(*) FROM ministry_assignments WHERE member_id=? AND status='active'");$q->execute([$memberId]);$counts['ministry']=(int)$q->fetchColumn();}catch(Throwable $e){}
    $stages=[['code'=>'OBSERVE','label'=>'Melihat dan mengenal','done'=>true],['code'=>'REACT','label'=>'Mulai merespons','done'=>$counts['posts']>0],['code'=>'CONNECT','label'=>'Terhubung dalam komunitas','done'=>$counts['circles']>0],['code'=>'SHARE','label'=>'Mengikuti pembelajaran','done'=>$counts['learning']>0],['code'=>'CONTRIBUTE','label'=>'Melayani dan berdampak','done'=>$counts['ministry']>0||$counts['impact']>0]];
    api_json(200,['success'=>true,'counts'=>$counts,'stages'=>$stages]);
}

// MY IMPACT PROJECT PORTFOLIO
if ($action === 'impact_projects' && $method === 'GET') {
    $needMember();$q=$pdo->prepare("SELECT id,title,description,category,status,impact_summary,created_at FROM g4114_mobile_impact_projects WHERE member_id=? ORDER BY created_at DESC");$q->execute([$memberId]);api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'impact_project' && $method === 'POST') {
    $needMember();$title=$cleanText($body['title']??'',150);$desc=$cleanText($body['description']??'',4000);$category=$cleanText($body['category']??'Inisiatif',80);$impact=$cleanText($body['impact_summary']??'',1000);
    if($title===''||$desc==='')api_json(422,['success'=>false,'message'=>'Judul dan deskripsi proyek wajib diisi.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_impact_projects(member_id,title,description,category,status,impact_summary,created_at) VALUES(?,?,?,?,'submitted',?,NOW())");$q->execute([$memberId,$title,$desc,$category,$impact]);api_json(201,['success'=>true,'project_id'=>(int)$pdo->lastInsertId(),'message'=>'Proyek dampak berhasil dicatat.']);
}

// AI CARE CHAT: persistent AI-first support with emergency escalation record.
if ($action === 'care_chat' && $method === 'GET') {
    $needMember();$q=$pdo->prepare("SELECT id FROM g4114_mobile_care_threads WHERE member_id=? ORDER BY id DESC LIMIT 1");$q->execute([$memberId]);$id=(int)$q->fetchColumn();
    if(!$id){$q=$pdo->prepare("INSERT INTO g4114_mobile_care_threads(member_id,created_at) VALUES(?,NOW())");$q->execute([$memberId]);$id=(int)$pdo->lastInsertId();}
    $q=$pdo->prepare("SELECT id,sender_type,body,created_at FROM g4114_mobile_care_messages WHERE thread_id=? ORDER BY id LIMIT 200");$q->execute([$id]);api_json(200,['success'=>true,'thread_id'=>$id,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'care_chat' && $method === 'POST') {
    $needMember();$thread=(int)($body['thread_id']??0);$text=$cleanText($body['body']??'',4000);if($text==='')api_json(422,['success'=>false,'message'=>'Pesan tidak boleh kosong.']);
    $q=$pdo->prepare("SELECT id FROM g4114_mobile_care_threads WHERE id=? AND member_id=?");$q->execute([$thread,$memberId]);if(!$q->fetchColumn())api_json(403,['success'=>false,'message'=>'Ruang Care tidak ditemukan.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_care_messages(thread_id,sender_type,body,created_at) VALUES(?,'member',?,NOW())");$q->execute([$thread,$text]);
    $risk=preg_match('/(bunuh diri|mengakhiri hidup|menyakiti diri|ingin mati|tidak aman|dipukul|dilecehkan|ancaman|darurat)/iu',$text)===1;
    if($risk){$q=$pdo->prepare("INSERT INTO g4114_mobile_care_requests(member_id,category,description,urgency,is_anonymous,status,created_at) VALUES(?,'Perlu pemeriksaan keselamatan',?,'emergency',0,'open',NOW())");$q->execute([$memberId,'Sinyal keselamatan terdeteksi pada percakapan AI Care. Pesan member: '.mb_substr($text,0,1500)]);}
    $cfg=__DIR__.'/ai_config.php';if(is_file($cfg))require_once $cfg;$url=defined('GENI_AI_API_URL')?GENI_AI_API_URL:'';$key=defined('GENI_AI_API_KEY')?GENI_AI_API_KEY:'';$model=defined('GENI_AI_MODEL')?GENI_AI_MODEL:'';
    if($url===''||$key===''||$model===''||!function_exists('curl_init')) api_json(503,['success'=>false,'message'=>'AI Care belum aktif. Konfigurasi penyedia AI di Hostinger belum lengkap. Pesanmu tersimpan; untuk bantuan segera hubungi orang tepercaya atau layanan darurat setempat.','escalated'=>$risk]);
    $reply='';
    if($url!==''&&$key!==''&&$model!==''&&function_exists('curl_init')){
      $q=$pdo->prepare("SELECT sender_type,body FROM g4114_mobile_care_messages WHERE thread_id=? ORDER BY id DESC LIMIT 12");$q->execute([$thread]);$history=array_reverse($q->fetchAll(PDO::FETCH_ASSOC));
      $msgs=[['role'=>'system','content'=>'Kamu AI Care GENETIC 4114. Berbahasa Indonesia, hangat, tenang, empatik, tidak menghakimi. Kamu bukan psikolog/dokter. Jangan mendiagnosis atau menjanjikan kerahasiaan absolut. Tanyakan keselamatan saat ada indikasi risiko. Untuk risiko bunuh diri, kekerasan, pelecehan, atau bahaya langsung, prioritaskan keselamatan, sarankan menghubungi orang tepercaya dan layanan darurat setempat serta jelaskan bahwa Tim Care manusia perlu menindaklanjuti. Jangan mengklaim petugas sudah dihubungi jika belum.']];
      foreach($history as $h)$msgs[]=['role'=>$h['sender_type']==='member'?'user':'assistant','content'=>$h['body']];
      $ch=curl_init($url);curl_setopt_array($ch,[CURLOPT_POST=>true,CURLOPT_RETURNTRANSFER=>true,CURLOPT_HTTPHEADER=>['Content-Type: application/json','Authorization: Bearer '.$key],CURLOPT_POSTFIELDS=>json_encode(['model'=>$model,'messages'=>$msgs,'temperature'=>0.5,'max_tokens'=>450]),CURLOPT_CONNECTTIMEOUT=>10,CURLOPT_TIMEOUT=>35]);$raw=curl_exec($ch);$http=(int)curl_getinfo($ch,CURLINFO_HTTP_CODE);curl_close($ch);$d=is_string($raw)?json_decode($raw,true):null;$candidate=trim((string)($d['choices'][0]['message']['content']??''));if($http>=200&&$http<300&&$candidate!=='')$reply=$candidate;
    }
    if($reply==='')api_json(503,['success'=>false,'message'=>'Layanan AI Care sedang tidak dapat dihubungi. Pesanmu tersimpan; silakan coba lagi.','escalated'=>$risk]);
    if($risk)$reply.="\n\nAku menangkap kemungkinan situasi yang perlu perhatian segera. Aku sudah membuat catatan prioritas untuk ditindaklanjuti Tim Care. Jika kamu dalam bahaya sekarang, jangan menunggu balasan aplikasi: hubungi orang tepercaya dan layanan darurat setempat.";
    $q=$pdo->prepare("INSERT INTO g4114_mobile_care_messages(thread_id,sender_type,body,created_at) VALUES(?,'care_ai',?,NOW())");$q->execute([$thread,$reply]);api_json(200,['success'=>true,'reply'=>$reply,'escalated'=>$risk]);
}
if ($action === 'care_request_update' && $method === 'POST') {
    if(!$isAdmin)api_json(403,['success'=>false,'message'=>'Akses khusus petugas Care/admin.']);$id=(int)($body['request_id']??0);$status=(string)($body['status']??'');$allowed=['open','assigned','in_progress','closed','referred'];if($id<1||!in_array($status,$allowed,true))api_json(422,['success'=>false,'message'=>'Status tindak lanjut tidak valid.']);
    $q=$pdo->prepare("UPDATE g4114_mobile_care_requests SET status=?,assigned_user_id=? WHERE id=?");$q->execute([$status,(int)$u['id'],$id]);api_json(200,['success'=>true,'message'=>'Status tindak lanjut diperbarui.']);
}

// PSYCHOLOGIST ADMINISTRATION: pending professionals are never public until verified.
if ($action === 'psychologist_admin_list' && $method === 'GET') {
    if(!$isAdmin)api_json(403,['success'=>false,'message'=>'Akses khusus administrator.']);$q=$pdo->query("SELECT id,display_name,specialties,credentials,license_number,bio,consultation_mode,status,verified_at FROM g4114_mobile_psychologists ORDER BY status,display_name");api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
if ($action === 'psychologist_admin_add' && $method === 'POST') {
    if(!$isAdmin)api_json(403,['success'=>false,'message'=>'Akses khusus administrator.']);$name=$cleanText($body['display_name']??'',150);$specialty=$cleanText($body['specialties']??'',500);$license=$cleanText($body['license_number']??'',100);$credential=$cleanText($body['credentials']??'',255);$bio=$cleanText($body['bio']??'',3000);$mode=$cleanText($body['consultation_mode']??'online,in_person',100);
    if($name===''||$specialty===''||$license===''||$credential==='')api_json(422,['success'=>false,'message'=>'Nama, spesialisasi, kredensial, dan nomor izin wajib diisi.']);
    $q=$pdo->prepare("INSERT INTO g4114_mobile_psychologists(display_name,specialties,credentials,license_number,bio,consultation_mode,status,created_at) VALUES(?,?,?,?,?,?,'pending',NOW())");$q->execute([$name,$specialty,$credential,$license,$bio,$mode]);api_json(201,['success'=>true,'psychologist_id'=>(int)$pdo->lastInsertId(),'message'=>'Profil psikolog dibuat sebagai pending. Verifikasi dokumen izin sebelum aktivasi.']);
}
if ($action === 'psychologist_verify' && $method === 'POST') {
    if(!$isAdmin)api_json(403,['success'=>false,'message'=>'Akses khusus administrator.']);$id=(int)($body['psychologist_id']??0);$verify=!empty($body['verified']);if($id<1)api_json(422,['success'=>false,'message'=>'ID psikolog tidak valid.']);$q=$pdo->prepare("UPDATE g4114_mobile_psychologists SET status=?,verified_at=? WHERE id=?");$q->execute([$verify?'active':'pending',$verify?date('Y-m-d H:i:s'):null,$id]);api_json(200,['success'=>true,'message'=>$verify?'Psikolog diverifikasi dan ditampilkan.':'Verifikasi psikolog dicabut.']);
}

if ($action === 'psychologist_bookings' && $method === 'GET') {
    $needMember();$q=$pdo->prepare("SELECT b.id,b.preferred_at,b.mode,b.reason,b.status,b.created_at,p.display_name,p.specialties FROM g4114_mobile_psychologist_bookings b JOIN g4114_mobile_psychologists p ON p.id=b.psychologist_id WHERE b.member_id=? ORDER BY b.created_at DESC LIMIT 100");$q->execute([$memberId]);api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
}
