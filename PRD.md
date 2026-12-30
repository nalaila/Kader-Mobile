PRODUCT REQUIREMENTS DOCUMENT (PRD)
Nama Produk: Kader Plus Mobile
Platform Target: Mobile (Android & iOS) via Flutter
Sistem Terintegrasi: Web Dashboard Admin (Laravel & MySQL)
Fokus Penggunaan: Pencatatan kesehatan balita Posyandu (Target: Kader lapangan)

1. Latar Belakang & Objektif
Kader Posyandu sering menghadapi kendala penumpukan antrean saat proses pencatatan manual dan masalah konektivitas internet (blank spot) di wilayah tugas. Kader Plus Mobile dirancang untuk mempercepat entry data melalui pemindaian QR Code (Smart Scan) dan memastikan aplikasi tetap 100% fungsional tanpa internet (Offline-First).

2. Kebutuhan Fungsional (Functional Requirements)
A. Autentikasi Pengguna
Logika Login: Pengguna diwajibkan masuk menggunakan 16 digit Nomor Induk Kependudukan (NIK) dan Kata Sandi.

Validasi: Sistem menolak panjang NIK di bawah 16 karakter dan memunculkan keyboard numerik.

Sumber Data: Akun terpusat dan dibuat melalui Web Dashboard Admin Laravel.

B. Smart Scan (Pemindaian Instan)
Alur Kerja: Kader memindai QR Code di buku KIA/kartu pasien -> Sistem langsung menampilkan banner verifikasi hijau ("Data ditemukan") -> Kader langsung mengisi form pemeriksaan (Berat Badan, Tinggi Badan, Lingkar Kepala) di layar yang sama.

Efisiensi: Mengeliminasi kebutuhan kader mencari nama pasien di daftar antrean manual.

C. Manajemen Data Pasien
Tampilan Profil: Menampilkan identitas statis pasien (Nama, Jenis Kelamin, Usia, Nama Ibu).

Akses Manual: Fitur cadangan jika kartu QR tertinggal, memungkinkan kader mencari dan membuka profil pasien dari daftar yang tersedia.

D. Daftar Tamu / Antrean
Fungsi: Modul pencatatan kehadiran untuk melacak siapa saja yang sudah datang ke meja Posyandu.

3. Arsitektur Offline-First & Sinkronisasi
Penyimpanan Lokal: Saat data berhasil di- input oleh kader (melalui Smart Scan maupun manual), data akan disimpan sementara di database lokal HP (seperti SQLite/Isar).

Mekanisme Sync: Aplikasi akan mengecek status internet di latar belakang. Jika online, data lokal yang baru dicatat akan ditembakkan secara otomatis ke REST API Laravel untuk diperbarui ke dalam MySQL.

4. Batasan Sistem (Out of Scope)
Peta Sebaran Interaktif (GeoJSON): Untuk menjaga aplikasi mobile tetap ringan dan fokus pada kecepatan entry data, visualisasi spasial peta sebaran pasien dan zona stunting ditunda/dikeluarkan dari versi mobile. Fitur analitik peta ini akan dikembangkan dan diakses secara eksklusif melalui Web Dashboard Admin.

5. Kebutuhan Antarmuka (User Interface)
Navigasi: Menggunakan Bottom Navigation Bar untuk akses cepat ke Beranda, Pasien, dan Profil.

Aksi Kilat: Penempatan fitur prioritas (Smart Scan dan Daftar Tamu) dalam bentuk card di bagian atas Beranda agar mudah dijangkau ibu jari.
