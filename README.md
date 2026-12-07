<div align="center">

# ☕🥐 Butter & Bean

**Aplikasi kafe roti, kue, dan kopi.**
Pilih menu, atur kopimu sendiri, pesan untuk diambil atau diantar, lacak pesanan, dan kumpulkan poin.

### 🌐 [Coba aplikasinya di sini](https://viollaputri24-0112.github.io/butter_bean/)

`https://viollaputri24-0112.github.io/butter_bean/`

Bisa dibuka di HP maupun laptop tanpa instal apa pun.
Daftar pakai **email** atau **akun Google**.

</div>

---

## ✨ Fitur

### 🧑 Pembeli
- **Beranda**: sapaan sesuai waktu, pencarian, banner promo, *Populer sekarang*, kartu poin, kategori, dan voucher
- **Menu** per kategori: Kopi, Non-kopi, Roti, Kue, Camilan
- **Atur pesanan sendiri**: ukuran S/M/L, suhu, susu (oat, almond), tingkat manis, extra shot, sirup, whipped cream
- **Keranjang & checkout**: ambil sendiri atau diantar, voucher, tukar poin, catatan untuk barista
- 💳 **Bayar online (simulasi)**: QRIS, transfer bank (BCA, BRI, Mandiri, BNI, BSI), dan e-wallet (GoPay, OVO, DANA, ShopeePay, LinkAja)
- 📍 **Lacak pesanan**: perkiraan waktu, tahapan, dan animasi cangkir beruap / motor pengantar
- ⭐ **Butter Points**: 1 poin tiap belanja Rp1.000, ditukar dengan potongan harga
- ❤️ Menu favorit, 🔔 pemberitahuan, ⭐ beri nilai, dan tombol **Pesan lagi**

### 🛠️ Admin
- Pesanan masuk per status, dengan ringkasan pendapatan hari ini
- Ubah status: *Terima & siapkan → Siap → Diantar → Selesai*, lalu poin pembeli otomatis bertambah
- Konfirmasi pembayaran online, tandai lunas, dan kirim ringkasan pesanan lewat WhatsApp
- **Kelola menu**: tambah, ubah harga, pilih gambar, tandai habis atau populer
- **Rekap**: harian / bulanan, grafik 7 hari, menu terlaris, rata-rata nilai, dan 📊 **download laporan PDF**
- Profil kafe, nomor WhatsApp, ongkir, voucher promo, dan kelola akun

### 🎨 Tampilan
- Nuansa cokelat kopi & krem, **mode gelap**
- Layar pembuka beranimasi, 3 halaman perkenalan
- Semua gambar menu **digambar dengan kode** (tanpa foto), jadi ringan dan bebas hak cipta
- Di laptop, aplikasi tampil di dalam **bingkai HP**

---

## 🔄 Alur pesanan

```
Pembeli pesan ─▶ Admin terima ─▶ Disiapkan ─▶ Siap ─▶ (Diantar) ─▶ Selesai ─▶ +poin ⭐
```

---

## 🧰 Teknologi

| Bagian | Yang dipakai |
|---|---|
| Aplikasi | **Flutter** (Dart), Material 3 |
| Login | **Firebase Authentication** (email & Google) |
| Database | **Cloud Firestore**, koleksi berawalan `bb_` |
| Keamanan | `firestore.rules`, tiap peran hanya bisa mengakses datanya sendiri |
| PDF & QR | paket `pdf`, `printing`, `qr_flutter` |
| Web online | **GitHub Pages**, otomatis lewat GitHub Actions |

> Butter & Bean memakai proyek Firebase yang sama dengan aplikasi KILAP Laundry.
> Datanya tetap terpisah: semua koleksi Butter & Bean diawali `bb_`.

---

## 📁 Susunan folder

```
lib/
├── main.dart              ← memilih tampilan sesuai peran akun
├── theme/                 ← warna cokelat-krem, huruf, ukuran layar
├── models/                ← akun, menu, pesanan, pengaturan
├── data/                  ← menu bawaan, format tanggal
├── services/              ← login, data Firestore, keranjang, WhatsApp, laporan PDF
├── widgets/               ← ilustrasi menu, hiasan, voucher, bingkai HP, komponen dasar
├── pages/                 ← layar pembuka, perkenalan, masuk
├── pembeli/               ← PEMBELI: beranda, menu, keranjang, lacak, poin, akun
└── admin/                 ← ADMIN: pesanan, menu, rekap, lainnya
```

---

## ▶️ Menjalankan di laptop

```bash
flutter pub get
flutter run -d chrome
```

**Menjadi admin:** pemilik KILAP otomatis menjadi admin Butter & Bean.
Peran akun lain diubah dari aplikasi lewat **Lainnya → Kelola akun**.

---

<div align="center">
Dibuat oleh <b>Violla Putri</b> · 2026
</div>
