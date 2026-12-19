<div align="center">

# ☕🥐 Butter & Bean

**Aplikasi kafe roti, kue, dan kopi.**
Pilih menu, atur kopimu sendiri, pesan untuk diambil atau diantar kurir, lacak di peta, beri ulasan, dan kumpulkan poin.

### 🌐 [Coba aplikasinya di sini](https://viollaputri24-0112.github.io/butter_bean/)

`https://viollaputri24-0112.github.io/butter_bean/`

Bisa dibuka di HP maupun laptop tanpa instal apa pun.
Daftar pakai **email** atau **akun Google**.

<br>

<img src="docs/login.png" width="250" alt="Halaman masuk">&nbsp;&nbsp;
<img src="docs/beranda.png" width="250" alt="Beranda">&nbsp;&nbsp;
<img src="docs/detail.png" width="250" alt="Detail menu">

<sub>Halaman masuk · Beranda · Detail menu & Penilaian Produk</sub>

</div>

---

## ✨ Fitur

### 🧑 Pembeli
- **Beranda**: sapaan sesuai waktu, pencarian, banner promo, *Populer sekarang*, *Kata Pembeli*, kartu poin, kategori, dan voucher
- **Menu dengan foto asli** per kategori: Kopi, Non-kopi, Roti, Kue, Camilan
- **Atur pesanan sendiri**: ukuran S/M/L, suhu, susu (oat, almond), tingkat manis, extra shot, sirup, whipped cream
- **Keranjang & checkout**: ambil sendiri atau diantar, voucher, tukar poin, catatan untuk barista
- 💳 **Bayar online (simulasi)**: QRIS, transfer bank (BCA, BRI, Mandiri, BNI, BSI), dan e-wallet (GoPay, OVO, DANA, ShopeePay, LinkAja)
- 🗺️ **Lacak pesanan di peta asli** (OpenStreetMap): rute jalan dari kafe ke rumah, jarak, perkiraan waktu, dan motor kurir yang bergerak
- ⭐ **Ulasan ala Shopee**: bintang + komentar per menu setelah pesanan selesai, rata-rata nilai di kartu menu, dan halaman *Penilaian Produk*
- 🪙 **Butter Points**: 1 poin tiap belanja Rp1.000, ditukar dengan potongan harga
- ❤️ Menu favorit, 🔔 pemberitahuan, dan tombol **Pesan lagi**

### 🛵 Kurir
- Melihat **antaran tersedia** dan mengambilnya sendiri, atau ditugaskan admin
- Alamat pembeli (buka di Google Maps), chat WhatsApp, pengingat **tagih tunai**
- Tombol **Ambil pesanan → Sudah sampai**, poin pembeli otomatis bertambah
- Ringkasan antaran & uang tunai hari ini, dan riwayat antaran

### 🛠️ Admin
- Pesanan masuk per status, dengan ringkasan pendapatan hari ini
- Ubah status: *Terima & siapkan → Siap → Diantar → Selesai*
- Pilih kurir, konfirmasi pembayaran online, tandai lunas, kirim ringkasan lewat WhatsApp
- **Kelola menu**: tambah, ubah harga, foto, tandai habis atau populer
- **Rekap**: harian / bulanan, grafik 7 hari, menu terlaris, rata-rata nilai, dan 📊 **download laporan PDF**
- Profil kafe, jam buka, ongkir, voucher promo, kelola akun (pembeli / kurir / admin)
- **Isi data contoh**: ulasan contoh berlabel *"Contoh"* untuk presentasi, bisa dihapus lagi

### 🎨 Tampilan
- Tema **cerah** oranye-krem dengan foto asli, dan **mode gelap**
- Layar pembuka beranimasi, halaman masuk dengan foto, layar *"Sedang masuk..."*
- Di laptop, aplikasi bisa tampil di dalam **bingkai HP**

---

## 🔄 Alur pesanan

```
Pembeli pesan ─▶ Admin terima ─▶ Disiapkan ─▶ Siap ─▶ Kurir ambil ─▶ Diantar ─▶ Sampai ─▶ +poin 🪙 ─▶ Ulasan ⭐
```

---

## 👥 Peran akun

| Peran | Yang bisa dilakukan |
|---|---|
| **Pembeli** | Pesan, bayar, lacak, beri ulasan, tukar poin |
| **Kurir** | Ambil antaran, antar, tandai sudah sampai |
| **Admin** | Kelola pesanan, menu, kurir, voucher, rekap & laporan |

Akun baru otomatis menjadi **pembeli**. Admin mengubah peran lewat **Lainnya → Kelola akun**.

---

## 🧰 Teknologi

| Bagian | Yang dipakai |
|---|---|
| Aplikasi | **Flutter** (Dart), Material 3 |
| Login | **Firebase Authentication** (email & Google) |
| Database | **Cloud Firestore**, koleksi berawalan `bb_` |
| Keamanan | `firestore.rules`, tiap peran hanya bisa mengakses datanya sendiri |
| Peta | `flutter_map` + **OpenStreetMap**, rute dari OSRM, alamat dari Nominatim |
| Foto menu | [Unsplash](https://unsplash.com) (gratis dipakai) |
| PDF & QR | paket `pdf`, `printing`, `qr_flutter` |
| Web online | **GitHub Pages**, otomatis lewat GitHub Actions |

> Butter & Bean memakai proyek Firebase yang sama dengan aplikasi KILAP Laundry.
> Datanya tetap terpisah: semua koleksi Butter & Bean diawali `bb_`.

---

## 📁 Susunan folder

```
lib/
├── main.dart              ← memilih tampilan sesuai peran akun
├── theme/                 ← warna, huruf, ukuran layar
├── models/                ← akun, menu, pesanan, ulasan, pengaturan
├── data/                  ← menu bawaan, foto bawaan, format tanggal
├── services/              ← login, data Firestore, peta, keranjang, WhatsApp, laporan PDF
├── widgets/               ← kartu menu, ulasan, peta, motor kurir, voucher, bingkai HP
├── pages/                 ← layar pembuka, perkenalan, masuk
├── pembeli/               ← PEMBELI: beranda, menu, keranjang, bayar, lacak, poin, akun
├── kurir/                 ← KURIR: antaran, riwayat, akun
└── admin/                 ← ADMIN: pesanan, menu, rekap, lainnya
```

---

## ▶️ Menjalankan di laptop

```bash
flutter pub get
flutter run -d chrome
```

---

<div align="center">
Dibuat oleh <b>Violla Putri</b> · Universitas Putra Indonesia YPTK Padang · 2026
</div>
