# EcoBank Design System

Dokumen ini merupakan referensi resmi sistem desain **EcoBank** (Bank Sampah Digital) dengan pendekatan visual **Modern Fintech + Eco-Friendly** untuk aplikasi mobile bagi **Warga** dan **Admin/Pengelola**.

---

## 1. Gambaran Umum & Peran Pengguna

Antarmuka dirancang agar terlihat profesional, bersih, dan terpercaya layaknya layanan finansial modern, sekaligus ramah lingkungan dan mudah dipahami oleh masyarakat umum.

- **Warga:** Penyetor sampah yang memantau saldo, mengajukan setoran, melihat harga sampah, serta menarik tunai atau melakukan transfer bank.
- **Admin/Pengelola:** Petugas bank sampah yang memverifikasi setoran, menimbang berat aktual, mengelola pembayaran tunai, dan memantau statistik transaksi.

---

## 2. Palet Warna (Hex Color Tokens)

Palet warna mengutamakan kejernihan finansial dengan hijau zamrud tua (`#087F5B`) sebagai warna utama, hijau mint lembut (`#DDF5E9`) untuk sorotan wadah dan ikon, di atas latar abu-hijau sangat terang (`#F8FAF9`) dan kartu putih bersih (`#FFFFFF`).

### 2.1 Warna Aksen & Status Semantik

| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `accent` | `#087F5B` | Warna aksen utama brand |
| `success` | `#16A36A` | Status berhasil / terverifikasi |
| `on-success` | `#282828` | Teks/ikon di atas warna `success` |
| `success-container` | `#DDF5E9` | Latar lencana / wadah status berhasil |
| `on-success-container` | `#087C59` | Teks/ikon di atas `success-container` |
| `warning` | `#F4A340` | Status peringatan / menunggu |
| `on-warning` | `#172B24` | Teks/ikon di atas warna `warning` |
| `warning-container` | `#FEF3C7` | Latar lencana / wadah status menunggu |
| `on-warning-container` | `#92400E` | Teks/ikon di atas `warning-container` |

### 2.2 Light Mode (`light`)

| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `primary` | `#087F5B` | Tombol aksi utama, kartu saldo EcoBank, penanda navigasi aktif |
| `on-primary` | `#FFFFFF` | Teks/ikon di atas warna `primary` |
| `primary-container` | `#DDF5E9` | Latar lembut ikon kategori, lencana status positif, sorotan metrik |
| `on-primary-container` | `#087C59` | Teks/ikon di atas `primary-container` |
| `secondary` | `#172B24` | Elemen sekunder berpenekanan tinggi |
| `on-secondary` | `#FFFFFF` | Teks/ikon di atas `secondary` |
| `secondary-container` | `#E6EFEA` | Wadah sekunder lembut |
| `on-secondary-container` | `#172B24` | Teks/ikon di atas `secondary-container` |
| `error` | `#E45757` | Status gagal / ditolak / error validasi |
| `on-error` | `#1F1F1F` | Teks/ikon di atas `error` |
| `error-container` | `#FEE2E2` | Latar lencana / wadah status error |
| `on-error-container` | `#991B1B` | Teks/ikon di atas `error-container` |
| `background` | `#F8FAF9` | Latar belakang utama halaman |
| `on-background` | `#172B24` | Teks utama di atas `background` |
| `surface` | `#F8FAF9` | Permukaan dasar |
| `surface-lowest` | `#FFFFFF` | Permukaan kartu utama paling bersih |
| `surface-container-lowest` | `#FFFFFF` | Wadah/kartu tingkat terendah |
| `surface-container-low` | `#F1F5F3` | Wadah permukaan tingkat rendah |
| `surface-container` | `#E8EFEA` | Wadah permukaan standar |
| `surface-container-high` | `#DCE6E0` | Wadah permukaan tingkat tinggi |
| `on-surface` | `#172B24` | Teks utama ber-kontras tinggi di atas permukaan |
| `on-surface-variant` | `#5C6B64` | Teks sekunder / keterangan / label |
| `outline` | `#77857E` | Garis batas input atau elemen aktif |
| `outline-variant` | `#D5E0DA` | Garis tepi tipis kartu dan pemisah halus |

### 2.3 Dark Mode (`dark`)

| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `primary` | `#34D399` | Warna utama pada mode gelap |
| `on-primary` | `#052E20` | Teks/ikon di atas `primary` |
| `primary-container` | `#065F46` | Wadah sorotan utama mode gelap |
| `on-primary-container` | `#DDF5E9` | Teks/ikon di atas `primary-container` |
| `secondary` | `#A7F3D0` | Warna sekunder mode gelap |
| `on-secondary` | `#052E20` | Teks/ikon di atas `secondary` |
| `secondary-container` | `#1F332B` | Wadah sekunder mode gelap |
| `on-secondary-container` | `#DDF5E9` | Teks/ikon di atas `secondary-container` |
| `error` | `#FCA5A5` | Status gagal / error mode gelap |
| `on-error` | `#7F1D1D` | Teks/ikon di atas `error` |
| `error-container` | `#991B1B` | Latar wadah error mode gelap |
| `on-error-container` | `#FEE2E2` | Teks/ikon di atas `error-container` |
| `background` | `#0F1714` | Latar belakang utama mode gelap |
| `on-background` | `#E8EFEA` | Teks utama di atas `background` |
| `surface` | `#0F1714` | Permukaan dasar mode gelap |
| `surface-lowest` | `#141F1B` | Permukaan kartu utama mode gelap |
| `surface-container-lowest` | `#141F1B` | Wadah/kartu tingkat terendah mode gelap |
| `surface-container-low` | `#192621` | Wadah permukaan tingkat rendah mode gelap |
| `surface-container` | `#1F2E28` | Wadah permukaan standar mode gelap |
| `surface-container-high` | `#273932` | Wadah permukaan tingkat tinggi mode gelap |
| `on-surface` | `#E8EFEA` | Teks utama di atas permukaan mode gelap |
| `on-surface-variant` | `#9FB0A8` | Teks sekunder / keterangan mode gelap |
| `outline` | `#77857E` | Garis batas elemen mode gelap |
| `outline-variant` | `#2C3E36` | Garis tepi tipis kartu dan pemisah mode gelap |

---

## 3. Tipografi (Font & Ukuran Teks)

### 3.1 Font Family & Ikon
- **`Plus Jakarta Sans`** *(weights: `600`, `700`)*: Digunakan untuk judul (`display`, `headline`, `title`) dan angka saldo/metrik utama (`metric-lg`, `metric-md`) agar tampil tegas dan modern.
- **`Inter`** *(weights: `400`, `500`, `600`)*: Digunakan untuk teks isi (`body`), label formulir (`label`), daftar transaksi, dan metrik kecil (`metric-sm`) agar mudah dibaca di berbagai ukuran layar smartphone.
- **`Material Symbols Outlined`** *(axis: `wght,FILL@100..700,0..1`)*: Set ikon utama antarmuka (mis. `26px` untuk ikon logo brand, `20px` untuk ikon aksi di dalam input).

### 3.2 Skala Ukuran Teks

| Token | Font Family | Font Size | Font Weight | Line Height | Letter Spacing |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `display-lg` | `Plus Jakarta Sans` | `36px` | `700` | `44px` | `-0.5px` |
| `display-lg-mobile` | `Plus Jakarta Sans` | `28px` | `700` | `34px` | `-0.5px` |
| `headline-lg` | `Plus Jakarta Sans` | `22px` | `700` | `28px` | `-0.25px` |
| `headline-md` | `Plus Jakarta Sans` | `18px` | `600` | `24px` | `-0.15px` |
| `title-md` | `Plus Jakarta Sans` | `15px` | `600` | `20px` | `0px` |
| `body-lg` | `Inter` | `15px` | `400` | `22px` | `0px` |
| `body-md` | `Inter` | `14px` | `400` | `20px` | `0px` |
| `body-sm` | `Inter` | `12px` | `400` | `16px` | `0.1px` |
| `label-lg` | `Inter` | `14px` | `600` | `20px` | `0px` |
| `label-sm` | `Inter` | `12px` | `500` | `16px` | `0.1px` |
| `metric-lg` | `Plus Jakarta Sans` | `28px` | `700` | `34px` | `-0.5px` |
| `metric-md` | `Plus Jakarta Sans` | `16px` | `700` | `22px` | `-0.2px` |
| `metric-sm` | `Inter` | `13px` | `600` | `18px` | `0px` |

---

## 4. Border Radius (Shapes)

| Token | Nilai | Aturan Penggunaan |
| :--- | :--- | :--- |
| `sm` | `8px` | Elemen kecil / komponen kompak |
| `DEFAULT` | `12px` | Tombol utama/sekunder dan chip |
| `md` | `16px` | Kartu utama dan kartu informasi |
| `lg` | `20px` | Kartu utama dan kartu informasi berukuran besar |
| `xl` | `24px` | Wadah besar / modal / bottom sheet |
| `full` | `9999px` | Kapsul penuh untuk chip filter dan lencana status |

---

## 5. Shadow & Elevasi (Elevation & Depth)

- **Kartu Informasi & Daftar (`#FFFFFF`):** Mengandalkan pemisahan kontras dengan latar `#F8FAF9`, bayangan halus **`shadow-sm`**, serta garis tepi tipis `outline-variant` (`#D5E0DA` pada light mode / `#2C3E36` pada dark mode).
- **Kartu Saldo Utama (`#087F5B`):** Menggunakan warna solid penuh `#087F5B` agar langsung menjadi titik fokus visual **tanpa memerlukan bayangan berat** (hindari heavy drop shadow).

---

## 6. Aturan Layout & Spacing

### 6.1 Grid & Viewport
- **Sistem Grid:** **Fluid Mobile Grid** yang dioptimalkan untuk viewport smartphone referensi **`390px`** (tinggi referensi layar `min-h: 884px`, `max-w: 390px`, `mx-auto`).
- **Margin Sisi Halaman (`page-margin`):** `16px` di kiri dan kanan layar, dengan padding vertikal container utama `20px` (`py-gutter-xl`).
- **Ritme Spasi:** Menggunakan kelipatan **`4px` / `8px`**.
- **Jarak Antar Bagian & Kartu:** Pisahkan kartu dan bagian utama dengan jarak **`16px–24px`** (`gap-section: 24px` pada `<main>`, `gap-gutter-lg: 16px` antar field form) agar tampilan tetap lapang dan tidak terasa padat.

### 6.2 Token Spacing

| Token | Nilai | Penggunaan |
| :--- | :--- | :--- |
| `gutter-xs` | `4px` | Jarak mikro antar ikon dan teks atau elemen rapat |
| `gutter-sm` | `8px` | Jarak kecil antar elemen terkait |
| `gutter-md` | `12px` | Jarak menengah antar item di dalam kartu/daftar |
| `gutter-lg` | `16px` | Jarak standar antar kartu atau padding dalam kartu |
| `gutter-xl` | `20px` | Jarak longgar antar grup konten |
| `section` | `24px` | Jarak antar bagian utama halaman |
| `page-margin` | `16px` | Margin horizontal sisi kiri dan kanan layar |

---

## 7. Motion & Micro-interaction

Hanya menganimasikan properti **`transform`**, **`opacity`**, dan **warna**.

| Token | Duration | Delay | Timing Function | Penggunaan |
| :--- | :--- | :--- | :--- | :--- |
| `state-change` | `100ms` | `0ms` | `ease-out` | Perubahan status tombol, tab, atau chip |
| `surface-enter` | `250ms` | `0ms` | `cubic-bezier(0.2, 0, 0, 1)` | Kemunculan kartu atau panel baru |
| `surface-exit` | `150ms` | `0ms` | `cubic-bezier(0.3, 0, 1, 1)` | Penutupan kartu atau panel |

---

## 8. Aturan Konten, Bahasa & Bisnis UI

- **Bahasa:** Seluruh teks, tombol, label, menu, notifikasi, dan pesan status wajib menggunakan **Bahasa Indonesia** yang jelas dan mudah dipahami masyarakat umum.
- **Nada Suara:** Profesional, ramah, dan meyakinkan layaknya layanan perbankan digital modern.
- **Konsistensi Label Status:** Gunakan istilah baku secara konsisten:
  - *Menunggu*
  - *Berhasil*
  - *Gagal*
  - *Disetujui*
  - *Ditolak*
  - *Menunggu Verifikasi*
- **Aturan Tampilan Saldo:**
  - Jangan menampilkan saldo seolah-olah bertambah sebelum setoran diverifikasi oleh Admin/Pengelola.
  - Jangan mengurangi saldo sebelum penarikan atau transfer dikonfirmasi.

---

## 9. Referensi Komponen Inti & Pola Layar

- **`Button Primary` (`button-primary`):** `w-full`, `rounded` (`12px`), padding `12px 20px` (`py-gutter-md px-gutter-xl`), gap `8px`, warna `bg-light-primary` (`#087F5B`), teks `text-light-on-primary` (`#FFFFFF`) dengan `label-lg`, transisi `100ms ease-out`, serta state `hover:opacity-95`, `active:scale-95`, dan `focus-visible:ring-2` (`#087F5B`, `ring-offset-2`).
- **`Card` (Form / Info Card):** `rounded-md` (`16px`) hingga `rounded-lg` (`20px`), `bg-light-surface-container-lowest` (`#FFFFFF`), border `1px` `outline-variant` (`#D5E0DA`), padding `20px` (`p-gutter-xl`), `shadow-sm`, dan `gap-gutter-lg` (`16px`).
- **`Input Field`:** `rounded` (`12px`), `bg-light-surface` (`#F8FAF9`), border `1px` `outline-variant` (`#D5E0DA`), padding `12px` (`px-gutter-md py-gutter-md`; atau `pr-11` / `44px` di kanan jika disertai tombol ikon), teks `body-md`, placeholder `on-surface-variant` (`#5C6B64`), serta fokus `border-light-primary` + `ring-1` (`#087F5B`). Label input menggunakan `label-lg` dengan jarak `4px` (`gap-gutter-xs`).
- **`Icon Button` (mis. Toggle Password):** Ukuran `32px × 32px` (`w-8 h-8`), `rounded-full` (`9999px`), ikon `20px`, hover `bg-light-surface-container-low` (`#F1F5F3`).
- **`Brand Logo Badge`:** Ukuran `48px × 48px` (`w-12 h-12`), `rounded-md` (`16px`), `bg-light-primary` (`#087F5B`), `text-light-on-primary` (`#FFFFFF`), `shadow-sm`, ikon `26px`.
- **`Chip` / `Badge`:** `rounded-DEFAULT` (`12px`) untuk chip standar atau `rounded-full` (`9999px`) untuk filter dan lencana status/portal (`px-gutter-sm` `8px`, `py-0.5` `2px`, `bg-light-primary-container` `#DDF5E9`, `text-light-on-primary-container` `#087C59`, `label-sm`).
- **`Text Link`:** Warna `text-light-primary` (`#087F5B`) dengan `hover:underline`; menggunakan `label-sm` (`12px`, weight `500`) untuk tautan sekunder di dalam header field (mis. *Lupa kata sandi?* sejajar kanan dengan `justify-between gap-gutter-sm`) dan `label-lg` (`14px`, weight `600`) untuk tautan aksi utama di footer (mis. *Daftar akun*).

### Catatan Layar: Login Admin (`Masuk Admin`)
- Struktur vertikal `flex-col justify-between` dalam container `390px × 884px`.
- `<main>` berisi Brand Header (`EcoBank` + badge `Portal Pengelola` + judul `Masuk Admin` + deskripsi `body-md`) dan Form Card (`Email Pengelola`, `Kata Sandi` dengan toggle `visibility`/`visibility_off`, tombol `Masuk`).
- `<footer>` berada di bawah dengan padding `pt-gutter-lg` (`16px`) `pb-gutter-sm` (`8px`) dan teks `body-sm` rata tengah.

### Catatan Layar: Login Warga (`Masuk ke Akun Warga`)
- Struktur vertikal `flex-col justify-between` dalam container `390px × 884px`.
- `<main>` berisi Brand Header (`EcoBank` + subjudul `Bank Sampah Digital` tanpa badge portal + judul `Masuk ke Akun Warga` + deskripsi `body-md`) dan Form Card (`Email atau Nomor Telepon`, `Kata Sandi` dengan tautan `Lupa kata sandi?` serta toggle `visibility`/`visibility_off`, tombol `Masuk`).
- `<footer>` berisi ajakan `body-md` (*Belum punya akun EcoBank?*) dan tautan `label-lg` (*Daftar akun*).
