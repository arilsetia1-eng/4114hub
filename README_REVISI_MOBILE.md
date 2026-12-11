# GENETIC 4114 Mobile – revisi integrasi API

## Isi revisi
- API mobile menggunakan tabel token lama `mobile_tokens` (tidak memakai `mobile_api_tokens`).
- Endpoint `login`, `me`, `dashboard`, `learning`, `community`, `ministry`, dan `logout` tersedia.
- `community` membaca `communities` + `community_members` sesuai `database/migration_v2.sql`.
- `ministry` membaca `ministry_assignments` + `ministry_teams` sesuai `database/migration_v2.sql`.
- Halaman Komunitas dan Pelayanan pada aplikasi mengambil data dari API, bukan lagi dialog placeholder.
- Halaman login menggunakan teks Welcome to 4114 E-Mentoring GBI Jagakarsa, rata tengah, tanpa petunjuk bawah tombol, dengan animasi zoom/fade 1,4 detik.

## Pemasangan backend
Upload `backend/api/mobile.php` ke `public_html/api/mobile.php` (replace file API lama setelah membuat backup). File ini mengharapkan bootstrap HUB tetap berada di `public_html/includes/bootstrap.php` dan koneksi PDO tersedia sebagai `$pdo`.

API ini mengandalkan tabel `mobile_tokens` yang sudah dipakai oleh login mobile sebelumnya. Tidak menjalankan migration token baru dan tidak menghapus tabel/data.

## Catatan data
- Komunitas memakai tabel `communities` dan `community_members` yang didefinisikan pada migration HUB v2. Jika tabel tersebut belum ada, endpoint mengembalikan daftar kosong.
- Pelayanan memakai `ministry_teams` dan `ministry_assignments` yang didefinisikan pada schema/migration HUB. Endpoint menampilkan tim, peran, tanggal mulai, dan status. Jadwal pelayanan khusus belum tersedia pada skema tabel tersebut.
- Belajar & Mentoring memakai tabel `g4114_library`, `g4114_learning_assignments`, `g4114_learning_progress`, dan `g4114_group_members`.

## Build
Setelah source diunggah ke GitHub, jalankan workflow Build GENETIC 4114 Android APK. Flutter SDK tidak tersedia di lingkungan penyusunan paket ini, jadi build harus diverifikasi melalui GitHub Actions.

## Logo
ZIP sumber yang diterima tidak menyertakan file gambar logo sebagai aset project. Animasi zoom/fade pada identitas teks sudah diterapkan; untuk menanam logo gambar asli ke APK, tambahkan file logo PNG final ke `assets/images/` dan deklarasikan di `pubspec.yaml`.
