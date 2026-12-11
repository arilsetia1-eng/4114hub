<?php
declare(strict_types=1);

/*
 * GENETIC 4114 Mobile API
 * Deploy as: public_html/api/mobile.php
 * Uses the EXISTING mobile_tokens table. No new token table or migration required.
 * Actions: POST login, GET me, GET dashboard, GET learning, POST logout.
 */
require_once dirname(__DIR__) . '/includes/bootstrap.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('Pragma: no-cache');
header('X-Content-Type-Options: nosniff');

function api_json(int $status, array $payload): never {
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}
function api_body(): array {
    $raw = file_get_contents('php://input');
    if ($raw === false || $raw === '') return $_POST;
    $data = json_decode($raw, true);
    return is_array($data) ? $data : $_POST;
}
function api_table_exists(PDO $pdo, string $table): bool {
    $q = $pdo->prepare('SHOW TABLES LIKE ?');
    $q->execute([$table]);
    return (bool)$q->fetchColumn();
}
function api_bearer_token(): string {
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (!$header && function_exists('getallheaders')) {
        $headers = getallheaders();
        $header = $headers['Authorization'] ?? $headers['authorization'] ?? '';
    }
    return preg_match('/^Bearer\s+([A-Za-z0-9._-]+)$/i', trim((string)$header), $m) ? $m[1] : '';
}
function api_public_user(array $u): array {
    return [
        'id' => (int)$u['id'],
        'member_id' => $u['member_id'] !== null ? (int)$u['member_id'] : null,
        'email' => $u['email'] ?? null,
        'name' => ($u['full_name'] ?? '') ?: (($u['email'] ?? '') ?: 'Anggota GENETIC'),
        'role' => $u['role'] ?? null,
        'member_code' => $u['member_code'] ?? null,
        'phone' => $u['phone'] ?? null,
        'date_of_birth' => $u['date_of_birth'] ?? null,
        'membership_status' => $u['membership_status'] ?? null,
    ];
}
function api_user_from_token(PDO $pdo): ?array {
    $token = api_bearer_token();
    if ($token === '') return null;
    $hash = hash('sha256', $token);
    $q = $pdo->prepare(
        "SELECT u.id, u.member_id, u.email, u.role, u.status,
                m.member_code, m.full_name, m.phone, m.date_of_birth, m.membership_status
         FROM mobile_tokens t
         INNER JOIN users u ON u.id = t.user_id
         LEFT JOIN members m ON m.id = u.member_id
         WHERE t.token_hash = ? AND t.revoked_at IS NULL
           AND t.expires_at > NOW() AND u.status = 'active'
         LIMIT 1"
    );
    $q->execute([$hash]);
    $user = $q->fetch(PDO::FETCH_ASSOC);
    if (!$user) return null;
    $touch = $pdo->prepare('UPDATE mobile_tokens SET last_used_at = NOW() WHERE token_hash = ?');
    $touch->execute([$hash]);
    return $user;
}

try {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    $body = api_body();
    $action = (string)($_GET['action'] ?? $body['action'] ?? '');

    // LOGIN: preserve the existing HUB login and mobile_tokens mechanism.
    if ($action === 'login' && $method === 'POST') {
        $login = trim((string)($body['login_id'] ?? ''));
        $password = (string)($body['password'] ?? '');
        $device = trim((string)($body['device_name'] ?? 'GENETIC 4114 Android'));
        if ($login === '' || $password === '') {
            api_json(422, ['success' => false, 'message' => 'Identitas login dan kata sandi wajib diisi.']);
        }
        $u = null;
        $error = '';
        if (preg_match('/^\d{5}$/', $login)) {
            $q = $pdo->prepare(
                "SELECT u.*, m.member_code, m.full_name, m.phone, m.date_of_birth, m.membership_status
                 FROM users u INNER JOIN members m ON m.id = u.member_id
                 WHERE RIGHT(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(m.phone,'+',''),' ',''),'-',''),'(',''),')',''),5) = ?
                   AND u.status = 'active' LIMIT 2"
            );
            $q->execute([$login]);
            $matches = $q->fetchAll(PDO::FETCH_ASSOC);
            if (count($matches) === 1) $u = $matches[0];
            elseif (count($matches) > 1) $error = 'Lima digit terakhir nomor WhatsApp tidak unik. Hubungi admin.';
        } elseif (filter_var($login, FILTER_VALIDATE_EMAIL)) {
            $q = $pdo->prepare(
                "SELECT u.*, m.member_code, m.full_name, m.phone, m.date_of_birth, m.membership_status
                 FROM users u LEFT JOIN members m ON m.id = u.member_id
                 WHERE u.email = ? AND u.status = 'active' LIMIT 1"
            );
            $q->execute([strtolower($login)]);
            $u = $q->fetch(PDO::FETCH_ASSOC) ?: null;
        }
        if (!$u || !password_verify($password, (string)$u['password_hash'])) {
            api_json(401, ['success' => false, 'message' => $error !== '' ? $error : 'Identitas login atau kata sandi tidak sesuai.']);
        }
        $token = bin2hex(random_bytes(32));
        $tokenHash = hash('sha256', $token);
        $device = mb_substr($device !== '' ? $device : 'Mobile device', 0, 120);
        $save = $pdo->prepare(
            'INSERT INTO mobile_tokens (user_id, token_hash, device_name, created_at, expires_at)
             VALUES (?, ?, ?, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY))'
        );
        $save->execute([(int)$u['id'], $tokenHash, $device]);
        api_json(200, [
            'success' => true, 'message' => 'Login berhasil.', 'token' => $token,
            'token_type' => 'Bearer', 'expires_in' => 2592000,
            'user' => api_public_user($u),
        ]);
    }

    // All remaining actions require an authenticated, active HUB user.
    $u = api_user_from_token($pdo);
    if (!$u) api_json(401, ['success' => false, 'message' => 'Token tidak valid atau sudah kedaluwarsa. Silakan masuk kembali.']);
    $publicUser = api_public_user($u);
    $memberId = (int)($u['member_id'] ?? 0);

    if ($action === 'me' && $method === 'GET') {
        api_json(200, ['success' => true, 'user' => $publicUser]);
    }

    if ($action === 'dashboard' && $method === 'GET') {
        $counts = ['community_groups' => 0, 'learning_assignments' => 0];
        if ($memberId > 0 && api_table_exists($pdo, 'g4114_group_members')) {
            $q = $pdo->prepare("SELECT COUNT(*) FROM g4114_group_members WHERE member_id = ? AND status = 'active' AND ended_at IS NULL");
            $q->execute([$memberId]);
            $counts['community_groups'] = (int)$q->fetchColumn();
        }
        if ($memberId > 0 && api_table_exists($pdo, 'g4114_learning_assignments') && api_table_exists($pdo, 'g4114_library')) {
            $sql = "SELECT COUNT(*) FROM g4114_learning_assignments a
                    INNER JOIN g4114_library l ON l.id = a.library_id
                    WHERE l.status = 'published' AND a.start_at <= NOW()
                      AND (a.member_id = ? OR (a.member_id IS NULL AND a.group_id IN
                        (SELECT gm.group_id FROM g4114_group_members gm
                         WHERE gm.member_id = ? AND gm.status = 'active' AND gm.ended_at IS NULL)))";
            $q = $pdo->prepare($sql);
            $q->execute([$memberId, $memberId]);
            $counts['learning_assignments'] = (int)$q->fetchColumn();
        }
        api_json(200, ['success' => true, 'dashboard' => ['member' => $publicUser, 'counts' => $counts]]);
    }

    if ($action === 'learning' && $method === 'GET') {
        if ($memberId <= 0) api_json(200, ['success' => true, 'items' => []]);
        $required = ['g4114_library', 'g4114_learning_assignments', 'g4114_learning_progress', 'g4114_group_members'];
        foreach ($required as $table) {
            if (!api_table_exists($pdo, $table)) {
                api_json(503, ['success' => false, 'message' => 'Tabel pembelajaran belum lengkap: ' . $table . '. Hubungi administrator HUB.']);
            }
        }
        $sql = "SELECT a.id AS assignment_id, a.start_at, a.due_at,
                       l.title, l.content_type, l.stage_code, l.bible_reference, l.summary, l.body,
                       COALESCE(p.status, 'not_started') AS progress_status,
                       p.reflection, p.started_at, p.completed_at
                FROM g4114_learning_assignments a
                INNER JOIN g4114_library l ON l.id = a.library_id
                LEFT JOIN g4114_learning_progress p ON p.assignment_id = a.id AND p.member_id = ?
                WHERE l.status = 'published' AND a.start_at <= NOW()
                  AND (a.member_id = ? OR (a.member_id IS NULL AND a.group_id IN
                    (SELECT gm.group_id FROM g4114_group_members gm
                     WHERE gm.member_id = ? AND gm.status = 'active' AND gm.ended_at IS NULL)))
                ORDER BY a.start_at DESC, a.id DESC LIMIT 100";
        $q = $pdo->prepare($sql);
        $q->execute([$memberId, $memberId, $memberId]);
        api_json(200, ['success' => true, 'items' => $q->fetchAll(PDO::FETCH_ASSOC)]);
    }

    // COMMUNITY: use the HUB communities/community_members tables.
    if ($action === 'community' && $method === 'GET') {
        if ($memberId <= 0 || !api_table_exists($pdo, 'communities') || !api_table_exists($pdo, 'community_members')) {
            api_json(200, ['success' => true, 'items' => []]);
        }
        $q = $pdo->prepare("SELECT c.id, c.name, c.community_type, c.area, c.leader_name,
                                   c.meeting_schedule, c.description, cm.joined_at
                            FROM community_members cm
                            INNER JOIN communities c ON c.id = cm.community_id
                            WHERE cm.member_id = ? AND c.status = 'active'
                            ORDER BY c.name");
        $q->execute([$memberId]);
        api_json(200, ['success' => true, 'items' => $q->fetchAll(PDO::FETCH_ASSOC)]);
    }

    // MINISTRY: ministry assignments are defined in HUB migration_v2.sql.
    if ($action === 'ministry' && $method === 'GET') {
        if ($memberId <= 0 || !api_table_exists($pdo, 'ministry_assignments') || !api_table_exists($pdo, 'ministry_teams')) {
            api_json(200, ['success' => true, 'items' => []]);
        }
        $q = $pdo->prepare("SELECT a.id AS assignment_id, a.assignment_role, a.start_date,
                                   a.status AS assignment_status, a.notes,
                                   t.id AS team_id, t.name AS team_name, t.description AS team_description
                            FROM ministry_assignments a
                            INNER JOIN ministry_teams t ON t.id = a.team_id
                            WHERE a.member_id = ? AND a.status = 'active' AND t.status = 'active'
                            ORDER BY t.name");
        $q->execute([$memberId]);
        api_json(200, ['success' => true, 'items' => $q->fetchAll(PDO::FETCH_ASSOC)]);
    }

    if ($action === 'logout' && $method === 'POST') {
        $token = api_bearer_token();
        $q = $pdo->prepare('UPDATE mobile_tokens SET revoked_at = NOW() WHERE token_hash = ? AND revoked_at IS NULL');
        $q->execute([hash('sha256', $token)]);
        api_json(200, ['success' => true, 'message' => 'Logout berhasil.']);
    }

    api_json(404, ['success' => false, 'message' => 'Aksi API tidak dikenal.', 'available_actions' => ['POST login', 'GET me', 'GET dashboard', 'GET learning', 'GET community', 'GET ministry', 'POST logout']]);
} catch (Throwable $e) {
    error_log('GENETIC Mobile API: ' . $e->getMessage());
    api_json(500, ['success' => false, 'message' => 'Terjadi kesalahan server. Periksa error log hosting.']);
}
