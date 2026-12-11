# Revisi Logo GENETIC 4114 Movement

Perubahan pada paket ini:
- Logo terbaru dari pengguna disimpan di `assets/images/genetic_4114_movement.png`.
- Halaman login menampilkan logo lokal, bukan huruf G atau ikon Flutter.
- Logo menggunakan animasi zoom-in dan fade-in selama 1,4 detik.
- Konfigurasi `flutter_launcher_icons` membuat ikon aplikasi Android dari logo baru saat workflow GitHub Actions berjalan.
- Workflow menjalankan `dart run flutter_launcher_icons` sebelum analisis dan build APK.

## Upload ke GitHub
Ekstrak ZIP, lalu unggah seluruh isi folder `4114hub-main` ke root repository (folder `lib`, `assets`, `.github`, dan file YAML sejajar di root). Commit perubahan, lalu jalankan workflow Build GENETIC 4114 Android APK.

Catatan: Build APK harus dijalankan ulang agar ikon launcher baru masuk ke APK. Logo di halaman login adalah aset lokal sehingga tidak memerlukan internet.
