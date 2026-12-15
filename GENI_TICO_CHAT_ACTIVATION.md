# GENI & TICO Chat Update v1.4.1

- My Mentor now opens a GENI/TICO selector.
- Each mentor has a dedicated chat screen using the existing authenticated API and stored thread history.
- Server API can call an OpenAI-compatible Chat Completions provider and store GENI/TICO replies.

## Hostinger deployment
1. Back up `/api/mobile_modules.php`.
2. Upload `HOSTINGER_API/mobile_modules.php` to `public_html/api/mobile_modules.php`.
3. Upload `HOSTINGER_API/ai_config.example.php` as `public_html/api/ai_config.php`.
4. Edit `ai_config.php` on Hostinger: set the real API secret and a model enabled for the API project. API usage is billed separately from a ChatGPT subscription. Do not put the key in GitHub or Flutter.
5. Confirm PHP cURL is enabled.
6. Ensure `mobile.php` includes `mobile_modules.php` after authentication variables are initialized.
7. Run `migration_mobile_modules_v1.sql` once on the same production database if not already run.

## Build
Build and install a new APK after committing the Flutter changes. Existing installed APKs do not change automatically.

## Important status
PHP syntax should be checked after deployment. This environment has no Flutter/Dart SDK and no access to the live Hostinger database or AI secret. Thus this source is not yet production-tested. AI chat only produces live replies after the server-side key/configuration is installed.
