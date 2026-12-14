# GENETIC 4114 Mobile — Avatar Edition v1.3.0

## Isi mockup yang dimasukkan ke aplikasi
- Login cover GENETIC 4114 Movement tetap dipertahankan.
- Beranda Avatar Edition dengan identitas anggota, pintasan modul, Daily Pulse, dan navigasi Home/Circle/Journey/Chat/Saya.
- Buat Avatar: pilihan kategori wajah, rambut, pakaian, aksesori, dan palet warna (pratinjau UI).
- My Circle: tab Komunitas, Grupku, Rekomendasi dan contoh kartu komunitas.
- My Space: tab Semua, Cerita, Tanya, Doa; kartu posting, reaksi dan komentar (pratinjau).
- My Mentor: tampilan profil mentor dan simulasi percakapan.
- Kanal Anonim & Laporan: pilihan curhat/laporan, kategori, kontrol anonim, dan formulir.
- Daily Pulse: pilihan mood, simpan lokal sementara, dan visual Mood Journey 7 hari (contoh).
- Tim Care: lingkup pendampingan, tombol bantuan, chat cepat, konseling, jadwal, dan rujukan (UI).
- My Journey: tahapan Observe, React, Connect, Share, Contribute serta DISCOVER, BELONG, GROW, SERVE, REACH.
- 4114 Academy: katalog tampilan kelas.
- My Impact: portofolio pelayanan, proyek komunitas, aksi sosial, dan inisiatif pribadi.
- My People: pintu masuk relasi, chat, doa, dan grup.

## Status integrasi yang wajib diperhatikan
Source ini memperluas tampilan dan alur interaksi UI. Login, profil dan endpoint lama tetap dipertahankan. Layar modul baru adalah prototipe antarmuka; data komunitas contoh, posting, percakapan, mood history, kanal anonim, konseling, avatar, Academy dan My Impact BELUM otomatis tersimpan atau tersinkron ke HUB. Tombol-tombol yang memerlukan backend memberi keterangan dan tidak mengaku telah mengirim data.

Backend harus dikembangkan bertahap dengan autentikasi, otorisasi per role, kebijakan privasi, audit log, retensi data, dan SOP Tim Care sebelum fitur sensitif diaktifkan. Jangan menampilkan laporan anonim kepada admin umum. Jangan gunakan data contoh sebagai data anggota sungguhan.

## Build
Versi source: 1.3.0+17. Workflow GitHub Actions membangun APK release dan menetapkan nama Android GENETIC 4114 Mobile. Jalankan `flutter pub get`, `flutter analyze lib --no-fatal-infos`, dan `flutter build apk --release` pada lingkungan Flutter.

## Tidak dilakukan
- Tidak ada migrasi database.
- Tidak ada perubahan backend PHP.
- Tidak ada penghapusan atau duplikasi data anggota.


## v1.3.1+18 - Analyzer syntax fixes
- Fixed malformed widget nesting in Daily Pulse screen.
- Rebuilt the growth journey hero card with balanced widget arguments.
- Removed the unused ministry screen import from HomeScreen.
- Flutter Material import deprecation notices remain informational and are not compile errors; migration is deferred until the project's Flutter/UI dependency compatibility is confirmed.
