# PROMPT PEMBUATAN APLIKASI ECOBANK – BANK SAMPAH DIGITAL

Buatlah aplikasi mobile bernama **EcoBank (Bank Sampah Digital)** menggunakan Flutter dan Dart. Aplikasi ini digunakan untuk membantu masyarakat menyetorkan sampah yang memiliki nilai ekonomis dan mengelola hasil penjualannya secara digital.

Aplikasi harus memiliki desain modern, profesional, menarik, mudah digunakan, dan seluruh tampilannya menggunakan Bahasa Indonesia.

## 1. KONSEP UTAMA APLIKASI

EcoBank merupakan aplikasi bank sampah digital yang menghubungkan masyarakat dengan pengelola bank sampah.

Warga dapat menyetorkan sampah seperti:
- Plastik.
- Kertas.
- Kardus.
- Logam.
- Kaca.

Setelah sampah ditimbang dan diverifikasi oleh admin, warga dapat memilih salah satu metode pembayaran:

1. **Simpan ke Saldo EcoBank:** uang hasil penjualan sampah masuk ke saldo digital setelah setoran disetujui.
2. **Pembayaran Tunai:** warga menerima uang secara langsung dari pengelola bank sampah.

Saldo EcoBank dapat digunakan untuk mengajukan penarikan tunai atau transfer ke rekening bank melalui penyedia jasa pembayaran resmi.

## 2. JENIS PENGGUNA

Aplikasi memiliki dua jenis pengguna:

**A. Warga/Penyetor**
- Membuat akun.
- Login.
- Melihat harga sampah.
- Mengajukan setoran.
- Memilih pembayaran tunai atau saldo.
- Melihat saldo.
- Menarik uang.
- Transfer ke rekening bank.
- Melihat riwayat transaksi.
- Mengelola profil.

**B. Admin/Pengelola**
- Login sebagai admin.
- Mengelola data warga.
- Mengelola kategori dan harga sampah.
- Memverifikasi setoran.
- Mengelola pembayaran tunai.
- Mengelola penarikan.
- Memantau transfer bank.
- Melihat laporan transaksi.

## 3. DESAIN APLIKASI

Gunakan konsep desain **Premium Fintech + Eco-Friendly**.

Palet warna:
- Hijau utama: #087F5B.
- Hijau muda: #DDF5E9.
- Background: #F8FAF9.
- Putih: #FFFFFF.
- Teks utama: #172B24.
- Teks sekunder: #77857E.

Gunakan font Inter atau Plus Jakarta Sans.

Desain harus:
- Modern dan profesional.
- Minimalis dan elegan.
- Tidak terlalu ramai.
- Memiliki kartu dengan sudut membulat.
- Menggunakan ikon yang konsisten.
- Memiliki animasi ringan.
- Responsif pada berbagai ukuran smartphone.

## 4. HALAMAN AUTENTIKASI

Buat halaman berikut:

**Splash Screen**
- Logo EcoBank.
- Nama aplikasi.
- Slogan "Sampah Bernilai, Masa Depan Lestari".

**Onboarding**
1. Ubah sampah menjadi uang.
2. Simpan hasil setoran secara digital.
3. Tarik tunai atau transfer ke rekening bank.

**Login Warga**
- Email atau nomor telepon.
- Kata sandi.
- Tombol tampilkan kata sandi.
- Lupa kata sandi.
- Tombol masuk.
- Tautan daftar akun.

**Registrasi**
- Nama lengkap.
- Email.
- Nomor telepon.
- Alamat.
- Kata sandi.
- Konfirmasi kata sandi.
- Tombol daftar.

**Lupa Kata Sandi**
- Input email.
- Tombol kirim instruksi pemulihan.

**Login Admin**
- Email admin.
- Kata sandi.
- Tombol masuk sebagai admin.

Akun admin harus memiliki hak akses khusus dan tidak boleh dibuat melalui registrasi warga biasa.

## 5. DASHBOARD WARGA

Buat dashboard yang menarik dan profesional dengan menampilkan:

- Sapaan nama pengguna.
- Foto profil.
- Notifikasi.
- Kartu saldo EcoBank.
- Tombol Setor Sampah.
- Tombol Tarik Tunai.
- Tombol Transfer Bank.
- Total berat sampah terkumpul.
- Jumlah setoran.
- Total pendapatan.
- Harga sampah terbaru.
- Riwayat transaksi terakhir.

Gunakan bottom navigation:
1. Beranda.
2. Setor.
3. Dompet.
4. Riwayat.
5. Profil.

## 6. FITUR SETOR SAMPAH

Buat halaman kategori sampah yang menampilkan:
- Plastik.
- Kertas.
- Kardus.
- Logam.
- Kaca.

Setiap kategori menampilkan ikon, nama, dan harga per kilogram.

Buat formulir pengajuan setoran dengan:
- Kategori sampah.
- Perkiraan berat.
- Unggah foto sampah.
- Catatan tambahan.
- Estimasi nilai sampah.
- Tombol ajukan setoran.

Setelah pengajuan dikirim, tampilkan status menunggu verifikasi.

Admin kemudian:
- Memeriksa foto sampah.
- Menimbang sampah.
- Memasukkan berat aktual.
- Menentukan harga per kilogram.
- Melihat perhitungan total otomatis.
- Menyetujui atau menolak pengajuan.

Rumus:
Total pembayaran = Berat aktual × Harga per kilogram.

Setelah disetujui:
- Jika memilih saldo, uang dimasukkan ke saldo EcoBank.
- Jika memilih tunai, pembayaran dicatat sebagai pembayaran tunai dan tidak menambah saldo.

Jangan sampai satu setoran menghasilkan pembayaran tunai sekaligus saldo digital.

## 7. DOMPET DIGITAL ECOBANK

Buat halaman dompet yang menampilkan:
- Saldo tersedia.
- Total uang masuk.
- Total uang keluar.
- Tombol tarik tunai.
- Tombol transfer bank.
- Riwayat mutasi saldo.

Saldo hanya bertambah setelah setoran disetujui admin.

## 8. FITUR TARIK TUNAI

Warga dapat:
- Melihat saldo tersedia.
- Memasukkan nominal penarikan.
- Mengajukan penarikan.
- Memilih pengambilan uang di lokasi bank sampah.
- Melihat status permintaan.

Admin dapat:
- Memeriksa permintaan.
- Menyetujui atau menolak.
- Menyerahkan uang tunai.
- Mengonfirmasi penyerahan.

Saldo tidak boleh langsung dikurangi sebelum penyerahan uang dikonfirmasi. Selama permintaan diproses, gunakan mekanisme saldo tertahan atau reservasi saldo.

## 9. FITUR TRANSFER BANK

Buat halaman rekening bank dengan:
- Pilihan nama bank.
- Nomor rekening.
- Nama pemilik rekening.
- Tambah rekening.
- Daftar rekening tersimpan.

Buat halaman transfer dengan:
- Pilihan rekening tujuan.
- Nominal transfer.
- Biaya transfer jika ada.
- Ringkasan transaksi.
- Tombol konfirmasi.
- Status transfer.

Status:
- Menunggu.
- Diproses.
- Berhasil.
- Gagal.

Transfer nyata harus menggunakan penyedia jasa pembayaran resmi yang berwenang. Jika belum terintegrasi, gunakan simulasi yang diberi label jelas. Jangan mengklaim transfer berhasil sebelum ada konfirmasi dari penyedia pembayaran.

## 10. RIWAYAT TRANSAKSI

Tampilkan riwayat:
- Setoran sampah.
- Pembayaran tunai.
- Saldo masuk.
- Penarikan tunai.
- Transfer bank.

Setiap transaksi menampilkan:
- Nomor transaksi.
- Tanggal.
- Jenis transaksi.
- Nominal.
- Status.

Sediakan filter berdasarkan jenis dan tanggal transaksi.

## 11. PROFIL WARGA

Tampilkan:
- Foto profil.
- Nama lengkap.
- Email.
- Nomor telepon.
- Alamat.
- Edit profil.
- Pengaturan keamanan.
- Logout.

## 12. DASHBOARD ADMIN

Buat dashboard admin yang berbeda dari dashboard warga.

Tampilkan:
- Total warga terdaftar.
- Total sampah terkumpul.
- Total setoran.
- Total nilai transaksi.
- Setoran menunggu verifikasi.
- Penarikan menunggu persetujuan.
- Grafik statistik sampah.
- Aktivitas terbaru.

Gunakan navigasi:
1. Dashboard.
2. Setoran.
3. Pembayaran.
4. Warga.
5. Profil.

## 13. FITUR PENGELOLAAN ADMIN

Buat halaman:

**Manajemen Warga**
- Daftar warga.
- Pencarian warga.
- Detail warga.
- Status akun.

**Manajemen Kategori dan Harga**
- Tambah kategori.
- Ubah harga per kilogram.
- Aktifkan atau nonaktifkan kategori.

**Verifikasi Setoran**
- Melihat pengajuan.
- Memeriksa foto.
- Memasukkan berat aktual.
- Menghitung nilai pembayaran.
- Menyetujui atau menolak.

**Pembayaran Tunai**
- Melihat daftar pembayaran.
- Melihat nominal.
- Mengonfirmasi uang telah diserahkan.

**Manajemen Penarikan**
- Melihat permintaan penarikan.
- Menyetujui atau menolak.
- Mengonfirmasi penyerahan uang.

**Monitoring Transfer**
- Melihat rekening tujuan.
- Melihat nominal.
- Melihat biaya.
- Memantau status penyedia pembayaran.

**Laporan**
- Laporan setoran.
- Laporan pembayaran tunai.
- Laporan saldo.
- Laporan penarikan.
- Laporan transfer.
- Statistik bulanan.

## 14. DATABASE DAN BACKEND

Gunakan Firebase:
- Firebase Authentication.
- Cloud Firestore.
- Firebase Storage.
- Cloud Functions.
- Firebase Cloud Messaging.

Buat koleksi:
- users.
- categories.
- deposits.
- wallets.
- transactions.
- withdrawals.
- bank_accounts.
- transfers.
- notifications.
- app_settings.

Gunakan role:
- citizen.
- admin.

Semua perubahan saldo wajib dilakukan melalui backend yang aman. Jangan izinkan aplikasi Flutter mengubah saldo secara langsung.

Setiap transaksi harus dicatat dalam ledger atau riwayat transaksi agar perubahan saldo dapat dilacak.

Gunakan validasi data, autentikasi, dan Firebase Security Rules.

## 15. ATURAN PENTING

- Warga hanya dapat mengakses fitur warga.
- Admin hanya dapat mengakses fitur pengelolaan admin.
- Admin tidak dapat dibuat melalui registrasi biasa.
- Saldo tidak bertambah sebelum setoran diverifikasi.
- Pembayaran tunai tidak boleh sekaligus menambah saldo.
- Saldo tidak boleh negatif.
- Penarikan tunai harus dikonfirmasi setelah uang diserahkan.
- Transfer hanya dinyatakan berhasil setelah ada konfirmasi penyedia pembayaran.
- Hindari transaksi ganda.
- Semua transaksi harus mempunyai ID unik.
- Sediakan status berhasil, gagal, dan menunggu.
- Jangan menyimpan kredensial penyedia pembayaran di aplikasi Flutter.

## 16. HASIL AKHIR

Buat aplikasi EcoBank yang memiliki:
- Desain UI/UX modern.
- Login dan registrasi.
- Dua jenis pengguna.
- Dashboard warga.
- Dashboard admin.
- Pengajuan dan verifikasi setoran.
- Pembayaran tunai.
- Dompet digital.
- Penarikan tunai.
- Transfer bank.
- Riwayat transaksi.
- Profil pengguna.
- Integrasi Firebase.

Kerjakan secara bertahap, mulai dari desain dan autentikasi, kemudian fitur setoran, dompet, transaksi, dan admin.

Pastikan setiap fitur yang dibuat dapat diuji dan tidak hanya berupa tombol atau tampilan tanpa fungsi.
