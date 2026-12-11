<?php
declare(strict_types=1);
require dirname(__DIR__) . '/includes/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');
function out(int $status, array $data): never { http_response_code($status); echo json_encode($data, JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES); exit; }
function body_json(): array { $v=json_decode(file_get_contents('php://input'),true); return is_array($v)?$v:[]; }
function table_exists(PDO $pdo,string $table): bool { $q=$pdo->prepare('SHOW TABLES LIKE ?');$q->execute([$table]);return (bool)$q->fetchColumn(); }
function bearer_token(): string { $h=$_SERVER['HTTP_AUTHORIZATION']??''; if(!$h && function_exists('getallheaders')){$a=getallheaders();$h=$a['Authorization']??$a['authorization']??'';} return preg_match('/^Bearer\s+(.+)$/i',$h,$m)?trim($m[1]):''; }
function safe_user(PDO $pdo,int $uid): array { $q=$pdo->prepare("SELECT u.id,u.email,u.role,u.status,m.id member_id,m.member_code,m.full_name,m.phone,m.date_of_birth,m.membership_status FROM users u LEFT JOIN members m ON m.id=u.member_id WHERE u.id=? LIMIT 1");$q->execute([$uid]);$u=$q->fetch();if(!$u)out(401,['success'=>false,'message'=>'Akun tidak ditemukan.']);return ['id'=>(int)$u['id'],'name'=>$u['full_name']?:$u['email'],'email'=>$u['email'],'role'=>$u['role'],'member_id'=>$u['member_id']?(int)$u['member_id']:null,'member_code'=>$u['member_code'],'phone'=>$u['phone'],'date_of_birth'=>$u['date_of_birth'],'membership_status'=>$u['membership_status']]; }
$action=(string)($_GET['action']??'');
if($action==='login' && $_SERVER['REQUEST_METHOD']==='POST'){
  if(!table_exists($pdo,'mobile_api_tokens'))out(503,['success'=>false,'message'=>'API mobile belum disiapkan. Jalankan migration mobile_api_tokens.sql terlebih dahulu.']);
  $b=body_json();$login=trim((string)($b['login_id']??''));$pass=(string)($b['password']??'');$u=null;
  if(preg_match('/^\d{5}$/',$login)){$q=$pdo->prepare("SELECT u.* FROM users u INNER JOIN members m ON m.id=u.member_id WHERE RIGHT(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(m.phone,'+',''),' ',''),'-',''),'(',''),')',''),5)=? AND u.status='active' LIMIT 2");$q->execute([$login]);$rows=$q->fetchAll();if(count($rows)===1)$u=$rows[0];elseif(count($rows)>1)out(409,['success'=>false,'message'=>'Lima digit terakhir WhatsApp tidak unik. Hubungi pengurus.']);}
  elseif(filter_var($login,FILTER_VALIDATE_EMAIL)){$q=$pdo->prepare("SELECT * FROM users WHERE email=? AND status='active' LIMIT 1");$q->execute([strtolower($login)]);$u=$q->fetch();}
  if(!$u || !password_verify($pass,$u['password_hash']))out(401,['success'=>false,'message'=>'ID login atau kata sandi tidak sesuai.']);
  if(!in_array($u['role'],['member','mentor'],true))out(403,['success'=>false,'message'=>'Aplikasi mobile ini ditujukan untuk anggota dan mentor. Pengurus dapat menggunakan portal web.']);
  $raw=bin2hex(random_bytes(32));$hash=hash('sha256',$raw);$q=$pdo->prepare('INSERT INTO mobile_api_tokens(user_id,token_hash,expires_at,created_at) VALUES(?,?,DATE_ADD(NOW(),INTERVAL 30 DAY),NOW())');$q->execute([(int)$u['id'],$hash]);
  out(200,['success'=>true,'token'=>$raw,'expires_in'=>2592000,'user'=>safe_user($pdo,(int)$u['id'])]);
}
$raw=bearer_token();if($raw==='')out(401,['success'=>false,'message'=>'Token tidak ditemukan.']);
if(!table_exists($pdo,'mobile_api_tokens'))out(503,['success'=>false,'message'=>'Tabel token mobile belum tersedia.']);
$hash=hash('sha256',$raw);$q=$pdo->prepare("SELECT user_id FROM mobile_api_tokens WHERE token_hash=? AND expires_at>NOW() LIMIT 1");$q->execute([$hash]);$uid=(int)($q->fetchColumn()?:0);if(!$uid)out(401,['success'=>false,'message'=>'Sesi berakhir. Silakan masuk kembali.']);
$pdo->prepare('UPDATE mobile_api_tokens SET last_used_at=NOW() WHERE token_hash=?')->execute([$hash]);$user=safe_user($pdo,$uid);
if($action==='me')out(200,['success'=>true,'user'=>$user]);
if($action==='dashboard'){
 $mid=(int)($user['member_id']??0);
 $counts=['community_groups'=>0,'active_mentoring'=>null,'learning_assignments'=>0];
 if($mid && table_exists($pdo,'g4114_group_members')){
   $q=$pdo->prepare("SELECT COUNT(*) FROM g4114_group_members WHERE member_id=? AND status='active' AND ended_at IS NULL");
   $q->execute([$mid]);$counts['community_groups']=(int)$q->fetchColumn();
 }
 if($mid && table_exists($pdo,'mentoring_pairs')){
   try{$q=$pdo->prepare("SELECT COUNT(*) FROM mentoring_pairs WHERE member_id=? AND status='active'");$q->execute([$mid]);$counts['active_mentoring']=(int)$q->fetchColumn();}catch(Throwable $e){$counts['active_mentoring']=null;}
 }
 if($mid && table_exists($pdo,'g4114_learning_assignments') && table_exists($pdo,'g4114_group_members')){
   $q=$pdo->prepare("SELECT COUNT(*) FROM g4114_learning_assignments a
     JOIN g4114_library l ON l.id=a.library_id
     WHERE l.status='published' AND a.start_at<=NOW()
       AND (a.member_id=? OR (a.member_id IS NULL AND a.group_id IN
         (SELECT gm.group_id FROM g4114_group_members gm
          WHERE gm.member_id=? AND gm.status='active' AND gm.ended_at IS NULL)))");
   $q->execute([$mid,$mid]);$counts['learning_assignments']=(int)$q->fetchColumn();
 }
 out(200,['success'=>true,'dashboard'=>['member'=>$user,'counts'=>$counts]]);
}
if($action==='learning'){
 $mid=(int)($user['member_id']??0);
 if(!$mid)out(200,['success'=>true,'items'=>[]]);
 if(!table_exists($pdo,'g4114_learning_assignments') || !table_exists($pdo,'g4114_library') || !table_exists($pdo,'g4114_learning_progress') || !table_exists($pdo,'g4114_group_members')){
   out(503,['success'=>false,'message'=>'Tabel pembelajaran belum lengkap di HUB. Periksa g4114_library, g4114_learning_assignments, g4114_learning_progress, dan g4114_group_members.']);
 }
 try{
   $sql="SELECT a.id AS assignment_id,a.start_at,a.due_at,
       l.title,l.content_type,l.stage_code,l.bible_reference,l.summary,l.body,
       COALESCE(p.status,'not_started') AS progress_status,p.reflection,
       p.started_at,p.completed_at
     FROM g4114_learning_assignments a
     INNER JOIN g4114_library l ON l.id=a.library_id
     LEFT JOIN g4114_learning_progress p ON p.assignment_id=a.id AND p.member_id=?
     WHERE l.status='published' AND a.start_at<=NOW()
       AND (a.member_id=? OR (a.member_id IS NULL AND a.group_id IN
         (SELECT gm.group_id FROM g4114_group_members gm
          WHERE gm.member_id=? AND gm.status='active' AND gm.ended_at IS NULL)))
     ORDER BY a.start_at DESC,a.id DESC LIMIT 100";
   $q=$pdo->prepare($sql);$q->execute([$mid,$mid,$mid]);
   out(200,['success'=>true,'items'=>$q->fetchAll()]);
 }catch(Throwable $e){
   error_log('Mobile learning: '.$e->getMessage());
   out(500,['success'=>false,'message'=>'Materi gagal dimuat. Periksa struktur tabel dan error log HUB.']);
 }
}
if($action==='logout' && $_SERVER['REQUEST_METHOD']==='POST'){$pdo->prepare('DELETE FROM mobile_api_tokens WHERE token_hash=?')->execute([$hash]);out(200,['success'=>true]);}
out(404,['success'=>false,'message'=>'Endpoint tidak ditemukan.']);
