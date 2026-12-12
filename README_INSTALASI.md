# GENETIC 4114 Android

## Persyaratan
- Flutter stable (Dart SDK sesuai batas pada `pubspec.yaml`).
- API HUB aktif di `https://4114.gbijagakarsa.com/api/mobile.php`.

## Build Android
```bash
flutter pub get
dart run flutter_launcher_icons
flutter analyze lib --no-fatal-infos
flutter build apk --release
```

## Backend Hostinger
File PHP untuk dipasang tersedia pada `HOSTINGER_API/mobile.php` (salinan yang sama dengan `backend/api/mobile.php`). Cadangkan lalu ganti file `public_html/api/mobile.php` di hosting.

API ini menggunakan tabel `mobile_tokens` yang sudah digunakan oleh login HUB. **Jangan jalankan migration `mobile_api_tokens.sql` dan jangan membuat tabel token baru.** Tidak ada instruksi DROP atau penghapusan data.

## Endpoint
- `POST login`
- `GET me`
- `GET dashboard`
- `GET learning`
- `GET community`
- `GET ministry`
- `POST logout`

Semua endpoint selain login memerlukan `Authorization: Bearer <token>`.
