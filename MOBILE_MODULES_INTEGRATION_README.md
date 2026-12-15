# GENETIC 4114 Mobile Modules API – v1

This patch adds persistent backend endpoints for My Circle, My Space, Daily Pulse, Tim Care requests, GENI/TICO message storage, psychologist directory/booking, and Superadmin Circle-message monitoring. It reuses the existing `users`, `members`, `mobile_tokens`, and existing bootstrap/database connection. It does not create a second member identity table.

## Deploy order

1. Back up the live database and current `public_html/api/mobile.php`.
2. Upload `HOSTINGER_API/mobile.php` to `public_html/api/mobile.php`.
3. Upload `HOSTINGER_API/mobile_modules.php` to `public_html/api/mobile_modules.php`.
4. Run `HOSTINGER_API/migration_mobile_modules_v1.sql` once in the existing HUB database.
5. Keep `includes/bootstrap.php`, `config.php`, `users`, `members`, and `mobile_tokens` unchanged.
6. Build the Flutter app from this source and test using a non-production test account first.

## Endpoints added

- `GET circles`, `POST circle_create`, `POST circle_join`
- `GET circle_members?circle_id=`, `GET/POST circle_messages`
- `GET space_feed[&type=story|question|prayer]`, `POST space_post`, `POST space_comment`
- `GET/POST daily_pulse`
- `POST care_request`, `GET care_requests` (admin/manager only)
- `GET mentor_thread?mentor_type=geni|tico|human`
- `GET/POST mentor_messages`
- `GET psychologists`, `POST psychologist_booking`
- `GET admin_circle_messages` (admin/manager only; access is written to audit log)

## Important implementation boundaries

- The API stores GENI/TICO conversation messages but does NOT generate AI replies. A server-side AI provider integration, secret key management, prompt policy, moderation, and escalation workflow must be configured before GENI/TICO can respond intelligently.
- Psychologist records are hidden until `verified_at` is set and `status='active'`. A trusted admin workflow must verify credentials/license before activation.
- Care requests are persisted and visible to admin/manager roles. This patch does not create an on-call roster, emergency dispatch, or guarantee response time. Configure human coverage and emergency protocol before launch.
- Superadmin message monitoring is technically supported by `admin_circle_messages`; members must be clearly informed before using Circle that authorized administrators can review conversations. Access is audit-logged.
- This patch does not yet replace every mockup widget in `avatar_modules_screen.dart`. Flutter service methods are added, but screen-level forms/list states still require integration and QA. Do not call the whole app production-ready yet.

## Validation

`php -l` passed for `mobile.php` and `mobile_modules.php` in the build environment. No live DB integration test was possible here. Flutter/Dart SDK is not installed in this environment, so `flutter analyze` and APK build were not run.
