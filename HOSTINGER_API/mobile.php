<?php
declare(strict_types=1);
/* GENETIC 4114 Mobile API - compatible with existing mobile_tokens */
require_once dirname(__DIR__) . '/includes/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('X-Content-Type-Options: nosniff');

function api_json(int $status, array $payload): never {
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}
function api_body(): array {
    $raw = file_get_contents('php://input');
    if (!$raw) return $_POST;
    $data = json_decode($raw, true);
    return is_array($data) ? $data : $_POST;
}
function api_table_exists(PDO $pdo, string $table): bool {
    $q = $pdo->prepare('SHOW TABLES LIKE ?'); $q->execute([$table]); return (bool)$q->fetchColumn();
}
function api_columns(PDO $pdo, string $table): array {
    if (!preg_match('/^[A-Za-z0-9_]+$/', $table)) return [];
    $q = $pdo->query('SHOW COLUMNS FROM `' . $table . '`');
    return array_map(static fn($r) => (string)$r['Field'], $q->fetchAll(PDO::FETCH_ASSOC));
}
function api_bearer_token(): string {
    $h = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (!$h && function_exists('getallheaders')) { $a = getallheaders(); $h = $a['Authorization'] ?? $a['authorization'] ?? ''; }
    return preg_match('/^Bearer\s+([A-Za-z0-9._-]+)$/i', trim((string)$h), $m) ? $m[1] : '';
}
function api_public_user(array $u): array {
    return [
        'id' => (int)$u['id'], 'member_id' => $u['member_id'] !== null ? (int)$u['member_id'] : null,
        'email' => $u['email'] ?? null, 'name' => ($u['full_name'] ?? '') ?: (($u['email'] ?? '') ?: 'Anggota GENETIC'),
        'role' => $u['role'] ?? null, 'member_code' => $u['member_code'] ?? null,
        'phone' => $u['phone'] ?? null, 'date_of_birth' => $u['date_of_birth'] ?? null,
        'membership_status' => $u['membership_status'] ?? null,
    ];
}
function api_user_from_token(PDO $pdo): ?array {
    $token = api_bearer_token(); if ($token === '') return null;
    $q = $pdo->prepare("SELECT u.id,u.member_id,u.email,u.role,u.status,m.member_code,m.full_name,m.phone,m.date_of_birth,m.membership_status
        FROM mobile_tokens t INNER JOIN users u ON u.id=t.user_id LEFT JOIN members m ON m.id=u.member_id
        WHERE t.token_hash=? AND t.revoked_at IS NULL AND t.expires_at>NOW() AND u.status='active' LIMIT 1");
    $q->execute([hash('sha256', $token)]); $u = $q->fetch(PDO::FETCH_ASSOC);
    if (!$u) return null;
    $touch = $pdo->prepare('UPDATE mobile_tokens SET last_used_at=NOW() WHERE token_hash=?'); $touch->execute([hash('sha256', $token)]);
    return $u;
}

try {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET'; $body = api_body();
    $action = (string)($_GET['action'] ?? $body['action'] ?? '');

    // PUBLIC REGISTRATION: creates one pending member record in the existing HUB database.
    if ($action === 'register' && $method === 'POST') {
        $name = trim((string)($body['full_name'] ?? ''));
        $email = strtolower(trim((string)($body['email'] ?? '')));
        $phone = trim((string)($body['phone'] ?? ''));
        $password = (string)($body['password'] ?? '');
        if ($name === '' || mb_strlen($name) > 150 || !filter_var($email, FILTER_VALIDATE_EMAIL) || $phone === '' || mb_strlen($phone) > 40 || strlen($password) < 10) {
            api_json(422, ['success'=>false,'message'=>'Lengkapi nama, email valid, nomor WhatsApp, dan password minimal 10 karakter.']);
        }
        try {
            $pdo->beginTransaction();
            // A matching name is treated as an existing member; do not create a second identity.
            $q = $pdo->prepare('SELECT id FROM members WHERE LOWER(TRIM(full_name)) = LOWER(TRIM(?)) LIMIT 1 FOR UPDATE');
            $q->execute([$name]);
            if ($q->fetchColumn()) {
                $pdo->rollBack();
                api_json(409, ['success'=>false,'code'=>'MEMBER_NAME_EXISTS','message'=>'Nama ini sudah terdaftar sebagai anggota GENETIC 4114. Silakan login atau hubungi administrator untuk bantuan akses akun.']);
            }
            $q = $pdo->prepare('SELECT id FROM members WHERE LOWER(email)=? LIMIT 1');
            $q->execute([$email]);
            $q2 = $pdo->prepare('SELECT id FROM users WHERE LOWER(email)=? LIMIT 1');
            $q2->execute([$email]);
            if ($q->fetchColumn() || $q2->fetchColumn()) {
                $pdo->rollBack();
                api_json(409, ['success'=>false,'code'=>'EMAIL_EXISTS','message'=>'Email sudah digunakan. Silakan login atau gunakan email lain.']);
            }
            $q = $pdo->prepare('SELECT id FROM members WHERE REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(phone,"+","")," ",""),"-",""),"(",""),")","") = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(?,"+","")," ",""),"-",""),"(",""),")","") LIMIT 1');
            $q->execute([$phone]);
            if ($q->fetchColumn()) {
                $pdo->rollBack();
                api_json(409, ['success'=>false,'code'=>'PHONE_EXISTS','message'=>'Nomor WhatsApp sudah tercatat. Silakan login atau hubungi administrator untuk verifikasi.']);
            }
            $q = $pdo->prepare("INSERT INTO members(member_code,full_name,email,phone,membership_status,created_at) VALUES(?,?,?,?, 'pending',NOW())");
            $q->execute([member_code($pdo), $name, $email, $phone]);
            $memberId = (int)$pdo->lastInsertId();
            $q = $pdo->prepare("INSERT INTO users(member_id,email,password_hash,role,status,created_at) VALUES(?,?,?,'member','active',NOW())");
            $q->execute([$memberId, $email, password_hash($password, PASSWORD_DEFAULT)]);
            $pdo->commit();
            api_json(201, ['success'=>true,'message'=>'Pendaftaran diterima. Status keanggotaan menunggu verifikasi pengurus. Silakan login setelah mendapat persetujuan.']);
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) $pdo->rollBack();
            error_log('GENETIC Mobile registration: '.$e->getMessage());
            api_json(500, ['success'=>false,'message'=>'Pendaftaran belum dapat diproses. Periksa kembali data atau hubungi administrator.']);
        }
    }

    if ($action === 'login' && $method === 'POST') {
        $login = trim((string)($body['login_id'] ?? '')); $password = (string)($body['password'] ?? '');
        if ($login === '' || $password === '') api_json(422, ['success'=>false,'message'=>'Identitas login dan kata sandi wajib diisi.']);
        $u = null; $error = '';
        if (preg_match('/^\d{5}$/', $login)) {
            $q = $pdo->prepare("SELECT u.*,m.member_code,m.full_name,m.phone,m.date_of_birth,m.membership_status FROM users u INNER JOIN members m ON m.id=u.member_id
                WHERE RIGHT(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(m.phone,'+',''),' ',''),'-',''),'(',''),')',''),5)=? AND u.status='active' LIMIT 2");
            $q->execute([$login]); $matches = $q->fetchAll(PDO::FETCH_ASSOC);
            if (count($matches) === 1) $u = $matches[0]; elseif (count($matches) > 1) $error = 'Lima digit terakhir WhatsApp tidak unik. Hubungi pengurus.';
        } elseif (filter_var($login, FILTER_VALIDATE_EMAIL)) {
            $q = $pdo->prepare("SELECT u.*,m.member_code,m.full_name,m.phone,m.date_of_birth,m.membership_status FROM users u LEFT JOIN members m ON m.id=u.member_id WHERE u.email=? AND u.status='active' LIMIT 1");
            $q->execute([strtolower($login)]); $u = $q->fetch(PDO::FETCH_ASSOC) ?: null;
        }
        if (!$u || !password_verify($password, (string)$u['password_hash'])) api_json(401, ['success'=>false,'message'=>$error ?: 'Identitas login atau kata sandi tidak sesuai.']);
        $token = bin2hex(random_bytes(32)); $hash = hash('sha256', $token);
        $device = mb_substr(trim((string)($body['device_name'] ?? 'GENETIC 4114 Android')), 0, 120);
        $q = $pdo->prepare('INSERT INTO mobile_tokens(user_id,token_hash,device_name,created_at,expires_at) VALUES(?,?,?,NOW(),DATE_ADD(NOW(),INTERVAL 30 DAY))');
        $q->execute([(int)$u['id'], $hash, $device ?: 'Mobile device']);
        api_json(200, ['success'=>true,'token'=>$token,'token_type'=>'Bearer','expires_in'=>2592000,'user'=>api_public_user($u)]);
    }

    $u = api_user_from_token($pdo);
    if (!$u) api_json(401, ['success'=>false,'message'=>'Token tidak valid atau sudah kedaluwarsa. Silakan masuk kembali.']);
    $public = api_public_user($u); $memberId = (int)($u['member_id'] ?? 0);
    require_once __DIR__ . '/mobile_modules.php';

    if ($action === 'me' && $method === 'GET') api_json(200, ['success'=>true,'user'=>$public]);

    if ($action === 'dashboard' && $method === 'GET') {
        $counts = ['community_groups'=>0,'learning_assignments'=>0];
        if ($memberId > 0 && api_table_exists($pdo,'g4114_group_members')) {
            $q = $pdo->prepare("SELECT COUNT(*) FROM g4114_group_members WHERE member_id=? AND status='active'"); $q->execute([$memberId]); $counts['community_groups'] = (int)$q->fetchColumn();
        }
        if ($memberId > 0 && api_table_exists($pdo,'g4114_learning_assignments') && api_table_exists($pdo,'g4114_library')) {
            $sql = "SELECT COUNT(*) FROM g4114_learning_assignments a INNER JOIN g4114_library l ON l.id=a.library_id
                WHERE l.status='published' AND a.start_at<=NOW() AND (a.member_id=? OR (a.member_id IS NULL AND a.group_id IN
                (SELECT gm.group_id FROM g4114_group_members gm WHERE gm.member_id=? AND gm.status='active')))";
            $q=$pdo->prepare($sql); $q->execute([$memberId,$memberId]); $counts['learning_assignments']=(int)$q->fetchColumn();
        }
        api_json(200,['success'=>true,'dashboard'=>['member'=>$public,'counts'=>$counts]]);
    }

    if ($action === 'learning' && $method === 'GET') {
        if ($memberId <= 0) api_json(200,['success'=>true,'items'=>[]]);
        foreach (['g4114_library','g4114_learning_assignments','g4114_learning_progress','g4114_group_members'] as $t) {
            if (!api_table_exists($pdo,$t)) api_json(503,['success'=>false,'message'=>'Tabel pembelajaran belum tersedia: '.$t]);
        }
        // group_members schema: id, group_id, member_id, assigned_at, ended_at, status.
        // Do not reference ended_at: this installation's table does not contain that field.
        $sql = "SELECT a.id AS assignment_id,a.start_at,a.due_at,l.title,l.content_type,l.stage_code,l.bible_reference,l.summary,l.body,
                COALESCE(p.status,'not_started') AS progress_status,p.reflection,p.started_at,p.completed_at
            FROM g4114_learning_assignments a INNER JOIN g4114_library l ON l.id=a.library_id
            LEFT JOIN g4114_learning_progress p ON p.assignment_id=a.id AND p.member_id=?
            WHERE l.status='published' AND a.start_at<=NOW() AND (a.member_id=? OR
                (a.member_id IS NULL AND a.group_id IN (SELECT gm.group_id FROM g4114_group_members gm WHERE gm.member_id=? AND gm.status='active')))
            ORDER BY a.start_at DESC,a.id DESC LIMIT 100";
        $q=$pdo->prepare($sql); $q->execute([$memberId,$memberId,$memberId]);
        api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
    }

    if ($action === 'community' && $method === 'GET') {
        if ($memberId <= 0 || !api_table_exists($pdo,'g4114_groups') || !api_table_exists($pdo,'g4114_group_members')) api_json(200,['success'=>true,'items'=>[]]);
        $sql = "SELECT gm.group_id,gm.assigned_at,gm.status AS membership_status,g.* FROM g4114_group_members gm
                INNER JOIN g4114_groups g ON g.id=gm.group_id WHERE gm.member_id=? AND gm.status='active' ORDER BY gm.assigned_at DESC";
        $q=$pdo->prepare($sql); $q->execute([$memberId]);
        api_json(200,['success'=>true,'items'=>$q->fetchAll(PDO::FETCH_ASSOC)]);
    }

    if ($action === 'ministry' && $method === 'GET') {
        if ($memberId <= 0) api_json(200,['success'=>true,'items'=>[],'message'=>'Akun ini belum terhubung ke data anggota.']);
        // Discover only existing ministry/service tables. No table is created or altered.
        $all = $pdo->query('SHOW TABLES')->fetchAll(PDO::FETCH_NUM); $candidates=[];
        foreach ($all as $row) {
            $table=(string)$row[0];
            if (!preg_match('/(ministry|pelayanan|service|serving)/i',$table)) continue;
            $cols=api_columns($pdo,$table);
            if (in_array('member_id',$cols,true)) $candidates[]=['table'=>$table,'columns'=>$cols];
        }
        $items=[];
        foreach ($candidates as $candidate) {
            $table=$candidate['table']; $cols=$candidate['columns'];
            $safeCols=array_values(array_filter($cols,static fn($c)=>!preg_match('/(password|token|secret|hash)/i',$c)));
            if (!$safeCols) continue;
            $quoted=implode(',',array_map(static fn($c)=>'`'.$c.'`',$safeCols));
            $sql='SELECT '.$quoted.' FROM `'.$table.'` WHERE `member_id`=? LIMIT 100';
            $q=$pdo->prepare($sql); $q->execute([$memberId]);
            foreach ($q->fetchAll(PDO::FETCH_ASSOC) as $row) { $row['_source_table']=$table; $items[]=$row; }
        }
        api_json(200,['success'=>true,'items'=>$items,'source_found'=>count($candidates)>0,
            'message'=>count($candidates)>0 ? null : 'Belum ditemukan tabel pelayanan yang memiliki relasi member_id. Data jadwal belum dapat ditampilkan.']);
    }

    if ($action === 'logout' && $method === 'POST') {
        $token=api_bearer_token(); $q=$pdo->prepare('UPDATE mobile_tokens SET revoked_at=NOW() WHERE token_hash=? AND revoked_at IS NULL');
        $q->execute([hash('sha256',$token)]); api_json(200,['success'=>true]);
    }
    api_json(404,['success'=>false,'message'=>'Aksi API tidak dikenal.','available_actions'=>['POST register','POST login','GET me','GET dashboard','GET learning','GET community','GET ministry','POST logout']]);
} catch (Throwable $e) {
    error_log('GENETIC Mobile API [' . $action . ']: ' . $e->getMessage());
    api_json(500,['success'=>false,'message'=>'Terjadi kesalahan server pada aksi '.$action.'. Hubungi administrator HUB.']);
}
