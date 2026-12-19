# EcoBank — Bank Sampah Digital

**EcoBank** adalah aplikasi mobile berbasis Flutter untuk pengelolaan **Bank Sampah Digital**. Aplikasi ini membantu pengguna mencatat akun secara aman menggunakan Firebase Authentication, memantau saldo tabungan sampah, mengajukan setoran sampah, serta melihat riwayat transaksi secara real-time melalui Cloud Firestore.

Proyek ini terhubung ke proyek Firebase **`ecobank-4ddd3`** melalui `lib/firebase_options.dart`.

---

## Fitur Utama

1. **Autentikasi**
   - Masuk (Login) dengan Email & Kata Sandi via Firebase Authentication.
   - Daftar Akun (Register) yang otomatis menyimpan profil awal pengguna ke koleksi `users` di Cloud Firestore (`uid`, `nama`, `email`, `saldo: 0`, `createdAt`).
   - Lupa Kata Sandi dengan pengiriman tautan reset (`sendPasswordResetEmail`).
   - Tampilkan/sembunyikan kata sandi (ikon mata) dan pesan error/sukses yang jelas melalui `SnackBar`.
   - Pemantauan status login real-time (`StreamBuilder` pada `authStateChanges()`).
2. **Beranda**
   - Ringkasan saldo tabungan hijau dan akses cepat aktivitas pengguna *(placeholder siap dikembangkan di branch `fitur-beranda`)*.
3. **Setor Sampah**
   - Pencatatan dan pengajuan setoran sampah terhubung ke Cloud Firestore *(placeholder siap dikembangkan di branch `fitur-setor`)*.
4. **Riwayat**
   - Daftar riwayat setoran dan transaksi pengguna secara real-time *(placeholder siap dikembangkan di branch `fitur-riwayat`)*.
5. **Profil**
   - Menampilkan informasi akun aktif langsung dari Firebase Auth & Cloud Firestore serta tombol Keluar (Logout) dengan dialog konfirmasi.

---

## Teknologi yang Digunakan

- **Flutter** (Material 3)
- **Dart** (SDK `^3.13.3`)
- **Firebase Core** (`firebase_core: ^5.3.0`)
- **Firebase Auth** (`firebase_auth: ^7.2.0`)
- **Cloud Firestore** (`cloud_firestore: ^7.3.0`)

---

## Struktur Folder

```text
lib/
├── firebase_options.dart      # Konfigurasi Firebase (ecobank-4ddd3)
├── main.dart                  # Inisialisasi Firebase, tema Material 3, & AuthGate
├── models/
│   └── user_model.dart        # Model data pengguna (koleksi Firestore `users`)
├── services/
│   └── auth_service.dart      # Layanan terpusat Firebase Auth & Firestore users
└── screens/
    ├── login_screen.dart      # Halaman masuk (login) & lupa kata sandi
    ├── register_screen.dart   # Halaman pendaftaran akun baru
    ├── main_navigation.dart   # Navigasi utama Bottom Navigation Bar (4 tab)
    ├── beranda_screen.dart    # Placeholder halaman Beranda
    ├── setor_screen.dart      # Placeholder halaman Setor Sampah
    ├── riwayat_screen.dart    # Placeholder halaman Riwayat Transaksi
    └── profil_screen.dart     # Halaman Profil & Keluar (Logout)
```

---

## Pembagian Tugas & Branch

| Branch | Penanggung Jawab | Peran | Fokus Pengembangan |
| :--- | :--- | :--- | :--- |
| `main` | Gede Bayu Putra Darmawan | Ketua | Kerangka dasar, autentikasi Firebase, navigasi utama, integrasi, & dokumentasi |
| `fitur-beranda` | *Anggota Tim* | Pengembang Fitur | Halaman Beranda (`lib/screens/beranda_screen.dart`) |
| `fitur-setor` | *Anggota Tim* | Pengembang Fitur | Halaman Setor Sampah (`lib/screens/setor_screen.dart`) |
| `fitur-riwayat` | *Anggota Tim* | Pengembang Fitur | Halaman Riwayat Transaksi (`lib/screens/riwayat_screen.dart`) |

---

## Cara Menjalankan Proyek

Pastikan Flutter SDK dan emulator/perangkat (Android, Web, atau platform yang dikonfigurasi) sudah tersedia.

1. **Clone repositori**
   ```bash
   git clone https://github.com/bayuputra300906/eco_bank.git
   cd eco_bank
   ```

2. **Unduh dependensi**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

---

## Alur Kerja Git Singkat (Untuk Anggota Tim)

```bash
# Pindah ke branch fitur masing-masing (buat baru jika belum ada)
git checkout -b fitur-beranda

# Setelah selesai mengerjakan perubahan
git add .
git commit -m "feat: deskripsi singkat perubahan"
git push -u origin fitur-beranda
```

Selanjutnya ajukan **Pull Request** ke branch `main` untuk ditinjau dan digabungkan oleh Ketua.
