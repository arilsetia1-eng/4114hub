# GENETIC 4114 Mobile — Flutter (Android & iOS)

Paket ini adalah fondasi aplikasi mobile khusus HUB. Backend tetap PHP/MySQL yang sudah digunakan oleh portal web. Paket ini **tidak mengganti database, config.php, sistem anggota, maupun login web**.

## Isi tahap pertama
- Flutter app dengan tema GENETIC 4114.
- Login menggunakan 5 digit terakhir WhatsApp + password untuk member/mentor, atau email + password sesuai mekanisme HUB.
- Token API disimpan memakai secure storage perangkat.
- Beranda mobile, profil anggota, dan daftar materi Belajar & Mentoring.
- Endpoint PHP API tambahan di `backend/api/mobile.php`.
- Migration token API yang bersifat additive.

## 1. Pasang API di HUB
1. Backup file dan database HUB.
2. Di phpMyAdmin, pilih database HUB dan jalankan `backend/database/mobile_api_tokens.sql`.
3. Upload `backend/api/mobile.php` ke folder `public_html/api/mobile.php` pada subdomain HUB. Pastikan `includes/bootstrap.php` tetap berada di `public_html/includes/bootstrap.php`.
4. Pastikan HTTPS aktif.
5. Uji endpoint login setelah aplikasi dikonfigurasi. Endpoint tidak menampilkan kredensial database.

Migration hanya membuat tabel `mobile_api_tokens`; tidak mengubah tabel users/members dan tidak menghapus data lama.

## 2. Konfigurasi Flutter
Edit `lib/config.dart`:
`apiBaseUrl = 'https://4114.gbijagakarsa.com/api/mobile.php';`
Sesuaikan domain jika alamat HUB berbeda.

## 3. Build Android
Install Flutter SDK dan Android Studio, lalu dari folder project:
```bash
flutter create --platforms=android,ios .  # generate platform folders once
flutter pub get
flutter run
flutter build apk --release
```
APK ada di `build/app/outputs/flutter-apk/app-release.apk`.

## 4. Build iOS
Build iOS membutuhkan macOS + Xcode:
```bash
flutter pub get
flutter build ios --release
```
Kemudian signing, bundle identifier, provisioning profile, dan distribusi App Store/TestFlight diatur di Xcode/App Store Connect.

## Catatan kompatibilitas backend
- App tahap awal membatasi login ke role `member` dan `mentor`. Admin/pastor/coordinator tetap menggunakan portal web.
- Endpoint `learning` membaca tabel `g4114_learning_assignments`, `g4114_library`, dan `g4114_learning_progress` jika tersedia. Bila belum tersedia, layar menampilkan keadaan kosong, bukan membuat tabel baru.
- Modul Academy, komunitas, pelayanan, sertifikat, notifikasi push, dan sinkronisasi offline belum diaktifkan dalam tahap pertama.
- Endpoint API ini memakai token bearer acak 256-bit, menyimpan hash token, dan masa berlaku 30 hari.
- Belum ada Flutter SDK di lingkungan pembuatan paket ini, sehingga `flutter analyze`, emulator, dan build APK/IPA belum dapat dijalankan di sini. Jalankan build di komputer yang memiliki Flutter SDK.

## Pengujian awal
1. Jalankan migration.
2. Upload API.
3. Ubah `apiBaseUrl`.
4. `flutter pub get` lalu `flutter run`.
5. Login dengan akun anggota uji.
6. Periksa dashboard, profil, dan materi belajar.

Jangan upload `config.php` atau kredensial database ke aplikasi Flutter. Aplikasi hanya menyimpan token API.

## 5. Build APK otomatis melalui GitHub Actions
Paket ini menyertakan `.github/workflows/build-android.yml`. Untuk menghasilkan APK tanpa memasang Flutter di komputer lokal:
1. Buat repository GitHub baru dan upload seluruh isi folder project ini.
2. Pastikan branch utama bernama `main` atau `master`.
3. Buka tab **Actions** pada repository. Workflow akan berjalan setelah push; bisa juga pilih **Build GENETIC 4114 Android APK** lalu **Run workflow**.
4. Tunggu proses selesai. Jika langkah `Analyze Dart source` dan `Build release APK` berhasil, buka hasil workflow dan unduh artifact `genetic-4114-hub-android-apk`.
5. Ekstrak artifact ZIP. File `app-release.apk` adalah installer Android.
6. Kirim APK ke HP Android, buka file tersebut, izinkan instalasi dari sumber yang dipilih bila diminta, lalu instal.

Catatan: GitHub Actions hanya membangun APK. Sebelum dipakai anggota, backend API harus sudah dipasang pada HTTPS dan `lib/config.dart` harus menunjuk ke domain HUB yang benar. Build belum dianggap lulus sampai workflow benar-benar dijalankan dan APK berhasil dipasang serta diuji pada perangkat.


## Revisi UI dan API mobile
- Logo GENETIC 4114 Movement disimpan lokal pada `assets/images/genetic_4114.png` dan ikut dikemas ke APK.
- Login menampilkan animasi fade-in + zoom-in satu kali (1,4 detik), seluruh identitas dan teks rata tengah.
- Petunjuk kredensial di bawah tombol MASUK dihapus.
- `learning` kini mengambil penugasan langsung untuk anggota atau melalui kelompok aktif, hanya materi berstatus `published`, dan menyertakan progres serta batas waktu.
- Academy dan Progres Pertumbuhan diarahkan ke layar pembelajaran yang tersedia. Komunitas dan Pelayanan membuka layar informasi; endpoint dan skema data khusus kedua modul tersebut belum tersedia dalam source ini.
- Backend learning melaporkan error server jika query gagal, bukan menyembunyikannya sebagai daftar materi kosong.
