# GENETIC 4114 Mobile v1.5.0 — Integrasi Modul HUB

Paket ini melanjutkan source Flutter yang dikirim pengguna. Identitas anggota tetap memakai `users`/`members` yang sudah ada; tidak membuat tabel anggota kedua.

## Perubahan source

- Flutter `ApiService`: Circle, Space, Daily Pulse, Care Chat, avatar profile, Journey, Impact, psikolog, booking, dan administrasi Care/Psikolog.
- My Circle: daftar Circle dari database, buat Circle, gabung, dan chat Circle.
- My Space: feed, filter Cerita/Tanya/Doa, posting, anonim, reaksi dukungan, dan komentar.
- Daily Pulse: check-in harian disimpan ke database dan riwayat tujuh hari.
- AI Care: percakapan tersimpan; menggunakan konfigurasi provider AI yang sama dengan GENI/TICO; deteksi kata kunci risiko membuat tiket prioritas untuk ditinjau petugas.
- Psikologi: direktori hanya menampilkan psikolog aktif yang `verified_at`-nya terisi; admin dapat mendaftarkan dan memverifikasi setelah memeriksa dokumen izin; anggota dapat membuat booking dan melihat riwayat.
- Avatar: preferensi avatar disimpan per member.
- My Journey: indikator dihitung dari aktivitas yang ada di HUB (circle, posting, pembelajaran, pelayanan, proyek dampak), bukan XP palsu.
- 4114 Academy: membuka materi/penugasan aktual dari endpoint `learning` yang sudah ada.
- My Impact: portofolio proyek member disimpan di tabel tambahan.
- Dashboard: Daily Pulse menyimpan pilihan dari beranda dan akses Psikologi ditambahkan.

## Instalasi backend — wajib sebelum APK memakai modul

1. Backup database Hostinger terlebih dahulu.
2. Buka phpMyAdmin untuk database GENETIC 4114 yang sedang dipakai.
3. Pilih database aktif, tab **Import**, lalu import `backend/api/migration_mobile_modules_v1.sql`.
4. Upload/replace `backend/api/mobile_modules.php` ke folder API website yang sama dengan `mobile.php` (contoh: `public_html/4114.gbijagakarsa.com/api/mobile_modules.php`).
5. `mobile.php` di source ini sudah memanggil `require_once __DIR__ . '/mobile_modules.php';`. Jika file `mobile.php` di Hostinger berbeda/lebih lama dan belum memanggilnya, upload file `backend/api/mobile.php` yang sudah disertakan setelah membandingkan konfigurasi database dan auth terlebih dahulu. Jangan menimpa config.php produksi.

Semua tabel migration bersifat tambahan dan tidak menghapus tabel/anggota lama. Migration menggunakan `CREATE TABLE IF NOT EXISTS`; tetap backup sebelum import.

## Aktifkan AI GENI, TICO, dan AI Care

Source ZIP hanya menyertakan `backend/api/ai_config.example.php`. Tidak ada `ai_config.php` berisi API key di ZIP ini, sehingga status key/model yang saat ini ada di Hostinger tidak dapat dibaca atau diverifikasi dari source.

1. Di folder API Hostinger yang sama dengan `mobile_modules.php`, buat `ai_config.php` dari `ai_config.example.php`.
2. Isi `GENI_AI_API_KEY` dengan API key provider yang sah, dan `GENI_AI_MODEL` dengan model yang tersedia pada akun API tersebut.
3. Jangan pernah mengunggah API key asli ke GitHub atau menaruhnya di Flutter.
4. Batasi akses HTTP langsung ke `ai_config.php` melalui aturan `.htaccess`/konfigurasi hosting. Jika memungkinkan simpan file rahasia di luar `public_html` dan sesuaikan path include.
5. Uji chat GENI, TICO, dan AI Care dari aplikasi. Bila config tidak ada atau provider gagal, endpoint mengembalikan status gagal yang jelas; aplikasi tidak menampilkan balasan contoh seolah-olah AI sungguhan.

## Psikolog

Admin menambahkan profil psikolog dengan nama, spesialisasi, kredensial, dan nomor izin. Status awal selalu `pending`. Periksa dokumen STR/SIPP dan identitas profesional secara manual sebelum menekan **Verifikasi**. Tidak ada profil psikolog contoh/fiktif yang dibuat otomatis. Hanya profil aktif-terverifikasi yang muncul kepada anggota.

## Tim Care

AI Care adalah dukungan awal, bukan pengganti psikolog atau petugas darurat. Beberapa kata kunci risiko akan membuat tiket prioritas pada antrean admin; ini hanya sinyal triase sederhana, bukan alat diagnosis dan dapat salah mendeteksi atau melewatkan risiko. Petugas harus memeriksa antrean dan menghubungi anggota sesuai SOP. Untuk ancaman langsung, anggota diarahkan menghubungi orang tepercaya dan layanan darurat setempat.

## Build Android

- Source menaikkan versi menjadi `1.5.0+21`.
- Workflow GitHub Actions tetap menghasilkan folder Android dengan `flutter create --platforms=android .` dan memasang repository Gradle.
- Jalankan `flutter pub get`, `flutter analyze lib --no-fatal-infos`, lalu `flutter build apk --release` melalui Actions.
- APK belum dibangun di lingkungan ini karena Flutter SDK tidak tersedia. Jangan menganggap APK produksi sudah lulus sebelum GitHub Actions sukses.

## Batas pengujian paket

PHP lint dijalankan untuk `mobile.php`, `mobile_modules.php`, dan `ai_config.example.php`. Pemeriksaan delimiter dasar dijalankan pada Dart yang diubah. Flutter analyzer/build dan pengujian API terhadap database Hostinger belum dapat dijalankan dari lingkungan ini. Jalankan migration dan deploy API terlebih dahulu, lalu uji semua alur pada akun uji.
