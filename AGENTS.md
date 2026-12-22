# AGENTS.md — EcoBank (Flutter + Firebase)

Panduan konteks dan konvensi kode untuk AI coding assistant pada proyek **EcoBank**.

## 1. Gambaran Proyek
- **Nama Aplikasi:** EcoBank (`aplikasi_eco_bank`)
- **Tech Stack:** Flutter (Dart), Firebase Authentication, Cloud Firestore
- **Peran Pengguna (Role):**
  - `warga`: Menyetor sampah, memantau riwayat, mengelola saldo & rekening bank di Dompet Digital, serta mengajukan penarikan tunai / transfer bank.
  - `admin`: Memverifikasi setoran, memproses permintaan penarikan & transfer bank, mengelola data warga, kategori/harga sampah, laporan statistik, serta informasi operasional unit.

## 2. Struktur Folder Utama (`lib/`)
- `lib/main.dart` — Entry point aplikasi dan inisialisasi Firebase.
- `lib/firebase_options.dart` — Konfigurasi Firebase platform.
- `lib/theme/app_theme.dart` — Design system (`AppColors`, `AppTypography`, `AppSpacing`, `AppRadius`, `AppShadows`).
- `lib/utils/formatters.dart` — Helper pemformatan (`AppFormatters.formatRupiah`, `formatWeight`, `formatDate`).
- `lib/services/`
  - `auth_service.dart` — Autentikasi Firebase Auth & stream profil user (`UserProfile`).
  - `deposit_service.dart` — Operasi simpan dan stream data setoran (`DepositRecord`).
- `lib/screens/`
  - `admin_login_screen.dart`, `warga_login_screen.dart`, `warga_register_screen.dart`
  - `warga/` — Dashboard, Form Setor, Penerimaan Setoran, Dompet Digital (`dompet_digital_screen.dart`), Riwayat, Profil Warga.
  - `admin/` — Dashboard, Verifikasi Setoran, Pembayaran (`pembayaran_admin_screen.dart`), Manajemen Warga (`manajemen_warga_screen.dart`), Profil Admin (`profil_admin_screen.dart`).

## 3. Skema Cloud Firestore
- **`users/{uid}`**
  - Field utama: `uid`, `nama`, `email`, `telepon`, `alamat`, `role` (`'warga'` / `'admin'`), `saldo` (`int`/`num`), `createdAt`.
  - Nested map opsional: `rekeningBank` (`bank`, `nomor`, `atasNama`).
- **`setoran/{docId}`**
  - Field utama: `userId`, `userName`, `jenisSampah`, `hargaPerKg`, `beratKg`, `totalNilai`, `metodePenerimaan` (`'saldo'` / `'tunai'`), `catatan`, `status` (cth: `'Menunggu'`, `'Disetujui'`), `tanggal`, `createdAt`.
- **`penarikan/{docId}`**
  - Field utama: `userId`, `userName`, `jumlah` (`int`), `metode` (`'tunai'` / `'transfer'`), `status` (`'Menunggu'`, `'Selesai'`, dll.), `createdAt`.
  - Tambahan untuk `metode: 'transfer'`: `bank`, `rekening`, `atasNama`.
- **`kategori_sampah/{slug}`**
  - Field utama: `nama`, `hargaPerKg`, `updatedAt`.
- **`pengaturan/operasional`**
  - Field utama: `namaUnit`, `alamat`, `jamOperasional`, `updatedAt`.

## 4. Aturan Penting & Konvensi Kode
- **UI & Tema:** Selalu gunakan token dari `AppColors`, `AppTypography`, `AppSpacing`, dan `AppRadius` di `lib/theme/app_theme.dart` daripada warna atau ukuran *hardcoded*.
- **Transaksi Penarikan:** Setiap pengajuan **Tarik Tunai** maupun **Transfer Bank** di sisi Warga *wajib* melakukan dua hal:
  1. Memotong `saldo` di `users/{uid}` dengan `FieldValue.increment(-nominal)`.
  2. Menambahkan dokumen baru ke koleksi `penarikan` dengan `status: 'Menunggu'` agar langsung tersinkronisasi *real-time* ke halaman Admin.
- **Safety Null & Casting:** Saat membaca angka dari Firestore (`Map<String, dynamic>`), selalu gunakan `as num?` diikuti `.toInt()` atau `.toDouble()`, dan bungkus ekspresi `??` dengan tanda kurung sebelum casting, contoh: `((data['jumlah'] ?? data['nominal']) as num?)?.toInt() ?? 0`.
- **Async BuildContext:** Selalu cek `if (!context.mounted) return;` atau `if (!mounted) return;` setelah operasi `await` sebelum menggunakan `Navigator` atau `ScaffoldMessenger`.

## 5. Perintah Verifikasi
- Analisis statis: `flutter analyze`
- Jalankan aplikasi: `flutter run`
- Setelah mengubah logika state atau Firestore, lakukan **Hot Restart (`R`)**, bukan sekadar Hot Reload.

## 6. Referensi Dokumen Proyek
- `PRD.md` — Kebutuhan produk & alur fitur.
- `DESIGN.md` — Panduan visual & UI/UX.