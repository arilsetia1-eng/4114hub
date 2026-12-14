# GENETIC 4114 Mobile – Avatar Edition UI v1.2

## Perubahan UI
- Identitas aplikasi menjadi **GENETIC 4114 Mobile** (termasuk label Android saat workflow build berjalan).
- Tema visual ungu, violet, pink dengan gaya kartu membulat.
- Beranda baru: greeting member, avatar placeholder, Daily Pulse, delapan pintasan fitur, dan tahapan pertumbuhan.
- Navigasi bawah: Home, Circle, Journey, Chat, Saya.
- Circle menggunakan endpoint community yang sudah ada.
- Journey menggunakan endpoint learning yang sudah ada.
- Saya menggunakan profil member yang sudah ada.
- Pintasan Pelayanan menggunakan endpoint ministry yang sudah ada.

## Fitur yang masih berupa tampilan / belum terhubung
Mockup memperlihatkan beberapa kemampuan yang membutuhkan API dan desain privasi tambahan. Dalam versi ini, My Mentor, Academy, Kanal Anonim, Daily Pulse, My People/Chat, dan My Impact belum menyimpan data baru. Dialog menjelaskan status integrasinya; tidak ada klaim bahwa pesan atau mood sudah tersimpan.

## Build
Workflow GitHub Actions menjalankan `flutter create --platforms=android .`, menetapkan label Android menjadi `GENETIC 4114 Mobile`, mengambil dependency, menganalisis kode, lalu membangun APK release.

## Catatan
- Backend PHP/MySQL tidak diubah.
- Tidak ada migrasi database.
- Tidak ada tabel atau endpoint baru yang diasumsikan.
- Versi source dinaikkan ke 1.2.0+15.


## Login cover update (v1.2.1)
- Login screen now follows the supplied GENETIC 4114 MOVEMENT cover reference.
- Uses the supplied artwork crop at `assets/images/genetic_login_cover.jpg`.
- Navy background, WhatsApp/email login field, password field with visibility toggle, and gold MASUK button.
- Authentication flow and API calls are unchanged.
