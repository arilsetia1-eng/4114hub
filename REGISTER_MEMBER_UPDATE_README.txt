GENETIC 4114 MOBILE v1.3.2 - MEMBER REGISTRATION UPDATE

ISI UPDATE
- Tombol daftar member baru pada halaman login Flutter.
- Halaman pendaftaran: nama lengkap, email, WhatsApp, password, konfirmasi password.
- API publik POST action=register.
- Menggunakan tabel members dan users yang sudah ada; tidak membuat database anggota baru.
- Menolak nama yang sudah tercatat (case-insensitive setelah trim), email duplikat, dan WhatsApp duplikat.
- Member baru dibuat dengan membership_status='pending', mengikuti pola register.php website.
- Password minimal 10 karakter, mengikuti aturan register.php website pada source yang diperiksa.

PEMASANGAN BACKEND
1. Backup file aktif /api/mobile.php di Hostinger.
2. Unggah file HOSTINGER_API/mobile.php dari ZIP ini untuk menggantikan /api/mobile.php.
3. Jangan menimpa config.php atau file koneksi database.
4. Tidak ada SQL migration yang diperlukan.

PEMASANGAN APLIKASI
1. Gunakan project Flutter pada folder 4114hub-main.
2. Build APK/AAB baru dengan version 1.3.2+19.
3. Uji pendaftaran baru, penolakan nama/email/WhatsApp duplikat, dan login.
4. APK lama tidak otomatis memperoleh tombol daftar; harus build dan distribusi versi baru.

CATATAN
- Jika nama sudah ada di tabel members walaupun belum memiliki akun login, pendaftaran ditolak. Admin perlu memverifikasi/membantu pemulihan akun lama; jangan membuat data anggota kedua.
- Dua orang berbeda dengan nama identik juga akan tertahan dan perlu verifikasi admin.
- Belum diuji terhadap database live Hostinger.
- PHP syntax check pada kedua salinan mobile.php lulus.
- Flutter/Dart SDK tidak tersedia di lingkungan ini; APK belum dibangun dan flutter analyze belum dijalankan.
