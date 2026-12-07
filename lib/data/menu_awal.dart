import '../models/menu.dart';

// =====================================================================
//  MENU BAWAAN
//  Otomatis disimpan ke Firebase saat admin pertama kali masuk.
//  Setelah itu menu bisa diubah dari halaman admin "Menu".
//
//  FOTO: taruh foto dengan nama file sesuai "foto" di folder assets/menu/
//  (misal assets/menu/cappuccino.jpg). Kalau belum ada, ilustrasi yang tampil.
// =====================================================================

const menuAwal = <Menu>[
  // ---------- Kopi ----------
  Menu(id: 'cappuccino', foto: 'cappuccino.jpg', nama: 'Cappuccino', kategori: Kategori.kopi, harga: 28000,
      deskripsi: 'Espresso, susu hangat, dan busa susu yang lembut.', gambar: Gambar.kopiPanas, populer: true),
  Menu(id: 'latte', foto: 'latte.jpg', nama: 'Caffè Latte', kategori: Kategori.kopi, harga: 27000,
      deskripsi: 'Espresso dengan banyak susu, rasanya halus.', gambar: Gambar.kopiPanas, populer: true),
  Menu(id: 'kopi-susu-aren', foto: 'kopi-susu-aren.jpg', nama: 'Es Kopi Susu Aren', kategori: Kategori.kopi, harga: 24000,
      deskripsi: 'Kopi susu dingin dengan gula aren asli.', gambar: Gambar.esKopi, populer: true),
  Menu(id: 'americano', foto: 'americano.jpg', nama: 'Americano', kategori: Kategori.kopi, harga: 22000,
      deskripsi: 'Espresso dan air panas, bold tanpa susu.', gambar: Gambar.espresso),
  Menu(id: 'mocha', foto: 'mocha.jpg', nama: 'Caffè Mocha', kategori: Kategori.kopi, harga: 30000,
      deskripsi: 'Espresso, cokelat, susu, dan whipped cream.', gambar: Gambar.kopiSusu),
  Menu(id: 'butter-latte', foto: 'butter-latte.jpg', nama: 'Butterscotch Latte', kategori: Kategori.kopi, harga: 32000,
      deskripsi: 'Latte dengan saus butterscotch khas Butter & Bean.', gambar: Gambar.kopiSusu, populer: true),

  // ---------- Non-kopi ----------
  Menu(id: 'matcha-latte', foto: 'matcha-latte.jpg', nama: 'Matcha Latte', kategori: Kategori.nonKopi, harga: 28000,
      deskripsi: 'Matcha Jepang dengan susu segar.', gambar: Gambar.matcha, populer: true),
  Menu(id: 'cokelat', foto: 'cokelat.jpg', nama: 'Cokelat Hangat', kategori: Kategori.nonKopi, harga: 25000,
      deskripsi: 'Cokelat pekat yang creamy.', gambar: Gambar.cokelat),
  Menu(id: 'teh-melati', foto: 'teh-melati.jpg', nama: 'Es Teh Melati', kategori: Kategori.nonKopi, harga: 15000,
      deskripsi: 'Teh melati segar, manisnya bisa diatur.', gambar: Gambar.teh),

  // ---------- Roti ----------
  Menu(id: 'croissant', foto: 'croissant.jpg', nama: 'Butter Croissant', kategori: Kategori.roti, harga: 22000,
      deskripsi: 'Croissant mentega berlapis-lapis, renyah di luar.', gambar: Gambar.croissant, populer: true),
  Menu(id: 'pain-chocolat', foto: 'pain-chocolat.jpg', nama: 'Croissant Cokelat', kategori: Kategori.roti, harga: 25000,
      deskripsi: 'Croissant dengan isian cokelat leleh.', gambar: Gambar.croissant),
  Menu(id: 'roti-sobek', foto: 'roti-sobek.jpg', nama: 'Roti Sobek Susu', kategori: Kategori.roti, harga: 20000,
      deskripsi: 'Roti lembut seperti kapas, cocok untuk sarapan.', gambar: Gambar.roti),
  Menu(id: 'cinnamon-roll', foto: 'cinnamon-roll.jpg', nama: 'Cinnamon Roll', kategori: Kategori.roti, harga: 24000,
      deskripsi: 'Roti gulung kayu manis dengan glaze manis.', gambar: Gambar.rotiManis),

  // ---------- Kue ----------
  Menu(id: 'red-velvet', foto: 'red-velvet.jpg', nama: 'Red Velvet Cake', kategori: Kategori.kue, harga: 32000,
      deskripsi: 'Sepotong kue red velvet dengan cream cheese.', gambar: Gambar.kue, populer: true),
  Menu(id: 'cheesecake', foto: 'cheesecake.jpg', nama: 'Burnt Cheesecake', kategori: Kategori.kue, harga: 35000,
      deskripsi: 'Cheesecake gosong di luar, lumer di dalam.', gambar: Gambar.cheesecake),
  Menu(id: 'tiramisu', foto: 'tiramisu.jpg', nama: 'Tiramisu', kategori: Kategori.kue, harga: 33000,
      deskripsi: 'Lapisan biskuit kopi dan krim mascarpone.', gambar: Gambar.kue),

  // ---------- Camilan ----------
  Menu(id: 'donat-gula', foto: 'donat-gula.jpg', nama: 'Donat Gula', kategori: Kategori.camilan, harga: 12000,
      deskripsi: 'Donat empuk bertabur gula halus.', gambar: Gambar.donat),
  Menu(id: 'kukis-cokelat', foto: 'kukis-cokelat.jpg', nama: 'Kukis Choco Chip', kategori: Kategori.camilan, harga: 15000,
      deskripsi: 'Kukis renyah dengan cokelat chip melimpah.', gambar: Gambar.kukis),
];
