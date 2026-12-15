-- GENETIC 4114 Mobile Modules v1
-- Uses existing members/users identities. Does not create a second member database.
-- Backup database before applying. All tables are additive and use InnoDB/utf8mb4.
CREATE TABLE IF NOT EXISTS g4114_mobile_circles (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 owner_member_id BIGINT UNSIGNED NOT NULL,
 name VARCHAR(100) NOT NULL,
 description VARCHAR(1000) NULL,
 visibility ENUM('public','private') NOT NULL DEFAULT 'private',
 status ENUM('active','archived','suspended') NOT NULL DEFAULT 'active',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 KEY idx_circle_owner(owner_member_id), KEY idx_circle_status(status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_circle_members (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 circle_id BIGINT UNSIGNED NOT NULL,
 member_id BIGINT UNSIGNED NOT NULL,
 role ENUM('owner','admin','member') NOT NULL DEFAULT 'member',
 status ENUM('pending','active','left','removed') NOT NULL DEFAULT 'pending',
 joined_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_circle_member(circle_id,member_id), KEY idx_circle_member(member_id,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_circle_messages (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 circle_id BIGINT UNSIGNED NOT NULL,
 member_id BIGINT UNSIGNED NOT NULL,
 body TEXT NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_circle_messages(circle_id,created_at), KEY idx_circle_sender(member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_space_posts (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 post_type ENUM('story','question','prayer') NOT NULL DEFAULT 'story',
 body TEXT NOT NULL,
 is_anonymous TINYINT(1) NOT NULL DEFAULT 0,
 status ENUM('draft','published','hidden','removed') NOT NULL DEFAULT 'published',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_space_feed(status,created_at), KEY idx_space_member(member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_space_comments (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 post_id BIGINT UNSIGNED NOT NULL,
 member_id BIGINT UNSIGNED NOT NULL,
 body TEXT NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_space_comments(post_id,created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_daily_pulse (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 pulse_date DATE NOT NULL,
 mood ENUM('Baik','Biasa','Berat','Butuh Dukungan') NOT NULL,
 note VARCHAR(1000) NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_member_pulse_day(member_id,pulse_date), KEY idx_pulse_date(pulse_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_care_requests (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 category VARCHAR(80) NOT NULL,
 description TEXT NOT NULL,
 urgency ENUM('normal','urgent','emergency') NOT NULL DEFAULT 'normal',
 is_anonymous TINYINT(1) NOT NULL DEFAULT 0,
 status ENUM('open','assigned','in_progress','closed','referred') NOT NULL DEFAULT 'open',
 assigned_user_id BIGINT UNSIGNED NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_care_queue(status,urgency,created_at), KEY idx_care_member(member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_mentor_threads (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 mentor_type ENUM('geni','tico','human') NOT NULL,
 mentor_user_id BIGINT UNSIGNED NULL,
 status ENUM('open','closed','referred') NOT NULL DEFAULT 'open',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_mentor_thread(member_id,mentor_type,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_mentor_messages (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 thread_id BIGINT UNSIGNED NOT NULL,
 sender_type ENUM('member','geni','tico','human','system') NOT NULL,
 sender_member_id BIGINT UNSIGNED NULL,
 sender_user_id BIGINT UNSIGNED NULL,
 body TEXT NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_mentor_messages(thread_id,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_psychologists (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 user_id BIGINT UNSIGNED NULL,
 display_name VARCHAR(150) NOT NULL,
 specialties VARCHAR(500) NOT NULL,
 credentials VARCHAR(255) NULL,
 license_number VARCHAR(100) NOT NULL,
 bio TEXT NULL,
 consultation_mode VARCHAR(100) NULL,
 verified_at DATETIME NULL,
 status ENUM('pending','active','inactive') NOT NULL DEFAULT 'pending',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_psych_license(license_number), KEY idx_psych_status(status,verified_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_psychologist_bookings (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 psychologist_id BIGINT UNSIGNED NOT NULL,
 preferred_at VARCHAR(40) NOT NULL,
 mode ENUM('online','in_person') NOT NULL DEFAULT 'online',
 reason TEXT NULL,
 status ENUM('requested','confirmed','completed','cancelled','referred') NOT NULL DEFAULT 'requested',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_psych_booking(psychologist_id,status,preferred_at), KEY idx_psych_member(member_id,created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS g4114_mobile_audit_logs (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 actor_user_id BIGINT UNSIGNED NOT NULL,
 action VARCHAR(100) NOT NULL,
 object_type VARCHAR(80) NOT NULL,
 object_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_audit_actor(actor_user_id,created_at), KEY idx_audit_object(object_type,object_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Additional persistence for member avatar, impact portfolio and AI Care conversations.
CREATE TABLE IF NOT EXISTS g4114_mobile_member_profiles (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 avatar_style VARCHAR(30) NOT NULL DEFAULT '3d',
 avatar_gender VARCHAR(20) NOT NULL DEFAULT 'neutral',
 avatar_skin VARCHAR(20) NOT NULL DEFAULT 'medium',
 avatar_hair VARCHAR(30) NOT NULL DEFAULT 'default',
 avatar_outfit VARCHAR(30) NOT NULL DEFAULT 'default',
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 UNIQUE KEY uq_mobile_profile_member(member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS g4114_mobile_impact_projects (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 title VARCHAR(150) NOT NULL,
 description TEXT NOT NULL,
 category VARCHAR(80) NOT NULL DEFAULT 'Inisiatif',
 status ENUM('submitted','reviewed','approved','completed','archived') NOT NULL DEFAULT 'submitted',
 impact_summary VARCHAR(1000) NULL,
 reviewed_by BIGINT UNSIGNED NULL,
 reviewed_at DATETIME NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_impact_member(member_id,created_at), KEY idx_impact_status(status,created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS g4114_mobile_care_threads (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 member_id BIGINT UNSIGNED NOT NULL,
 status ENUM('open','referred','closed') NOT NULL DEFAULT 'open',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 KEY idx_care_thread_member(member_id,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS g4114_mobile_care_messages (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 thread_id BIGINT UNSIGNED NOT NULL,
 sender_type ENUM('member','care_ai','human') NOT NULL,
 body TEXT NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 KEY idx_care_message_thread(thread_id,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS g4114_mobile_space_reactions (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 post_id BIGINT UNSIGNED NOT NULL,
 member_id BIGINT UNSIGNED NOT NULL,
 reaction VARCHAR(20) NOT NULL DEFAULT 'support',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_space_reaction(post_id,member_id),
 KEY idx_space_reaction_post(post_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
