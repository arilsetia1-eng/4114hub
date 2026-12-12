# GENETIC 4114 Mobile - Revisi 1.0.1

## Perubahan
- Login memakai logo GENETIC 4114 Movement lokal dengan animasi zoom-in + fade-in 1,4 detik.
- Tombol MASUK lebar penuh.
- Autentikasi tetap memakai tabel `mobile_tokens` yang sudah digunakan sistem login lama.
- API: `login`, `me`, `dashboard`, `learning`, `community`, `ministry`, `logout`.
- Modul Komunitas mengambil penempatan dari `g4114_groups` dan `g4114_group_members`.
- Modul Belajar mengambil materi published, assignment langsung/kelompok, dan progres dari tabel `g4114_*` yang sudah ada.
- Modul Pelayanan mencari tabel pelayanan yang sudah ada dan memiliki relasi `member_id`; tidak membuat tabel baru.
- Tidak ada migration DROP/ALTER/CREATE database.

## PENTING: pembaruan backend hosting
GitHub Actions hanya membangun APK. PHP tidak otomatis terpasang ke Hostinger.

1. Cadangkan file lama `public_html/api/mobile.php`.
2. Upload `HOSTINGER_API/mobile.php` ke `public_html/api/mobile.php` dan pilih Replace.
3. Jangan menjalankan migration token baru. API ini menggunakan `mobile_tokens`.

## Build APK
1. Upload isi folder project ke repository GitHub, mempertahankan struktur folder.
2. Commit changes.
3. Jalankan Actions workflow `Build GENETIC 4114 Android APK`.
4. Unduh artifact `genetic-4114-hub-android-apk`.

Versi APK dinaikkan ke `1.0.1+14` agar Android mengenali sebagai versi baru.

## Catatan modul Pelayanan
Endpoint hanya membaca tabel yang namanya mengandung `ministry`, `pelayanan`, `service`, atau `serving` dan memiliki kolom `member_id`. Jika tidak ditemukan, aplikasi memberi keterangan bahwa sumber data belum tersedia. Tidak ada nama tabel atau kolom pelayanan yang dikarang.
