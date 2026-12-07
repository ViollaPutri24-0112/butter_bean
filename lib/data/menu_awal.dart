import '../models/menu.dart';

// =====================================================================
//  MENU BAWAAN
//  Otomatis disimpan ke Firebase saat admin pertama kali masuk.
//  Setelah itu menu bisa diubah dari halaman admin "Menu".
// =====================================================================

const menuAwal = <Menu>[
  // ---------- Kopi ----------
  Menu(id: 'cappuccino', nama: 'Cappuccino', kategori: Kategori.kopi, harga: 28000,
      deskripsi: 'Espresso, susu hangat, dan busa susu yang lembut.', gambar: Gambar.kopiPanas, populer: true),
  Menu(id: 'latte', nama: 'Caffè Latte', kategori: Kategori.kopi, harga: 27000,
      deskripsi: 'Espresso dengan banyak susu, rasanya halus.', gambar: Gambar.kopiPanas, populer: true),
  Menu(id: 'kopi-susu-aren', nama: 'Es Kopi Susu Aren', kategori: Kategori.kopi, harga: 24000,
      deskripsi: 'Kopi susu dingin dengan gula aren asli.', gambar: Gambar.esKopi, populer: true),
  Menu(id: 'americano', nama: 'Americano', kategori: Kategori.kopi, harga: 22000,
      deskripsi: 'Espresso dan air panas, bold tanpa susu.', gambar: Gambar.espresso),
  Menu(id: 'mocha', nama: 'Caffè Mocha', kategori: Kategori.kopi, harga: 30000,
      deskripsi: 'Espresso, cokelat, susu, dan whipped cream.', gambar: Gambar.kopiSusu),
  Menu(id: 'butter-latte', nama: 'Butterscotch Latte', kategori: Kategori.kopi, harga: 32000,
      deskripsi: 'Latte dengan saus butterscotch khas Butter & Bean.', gambar: Gambar.kopiSusu, populer: true),

  // ---------- Non-kopi ----------
  Menu(id: 'matcha-latte', nama: 'Matcha Latte', kategori: Kategori.nonKopi, harga: 28000,
      deskripsi: 'Matcha Jepang dengan susu segar.', gambar: Gambar.matcha, populer: true),
  Menu(id: 'cokelat', nama: 'Cokelat Hangat', kategori: Kategori.nonKopi, harga: 25000,
      deskripsi: 'Cokelat pekat yang creamy.', gambar: Gambar.cokelat),
  Menu(id: 'teh-melati', nama: 'Es Teh Melati', kategori: Kategori.nonKopi, harga: 15000,
      deskripsi: 'Teh melati segar, manisnya bisa diatur.', gambar: Gambar.teh),

  // ---------- Roti ----------
  Menu(id: 'croissant', nama: 'Butter Croissant', kategori: Kategori.roti, harga: 22000,
      deskripsi: 'Croissant mentega berlapis-lapis, renyah di luar.', gambar: Gambar.croissant, populer: true),
  Menu(id: 'pain-chocolat', nama: 'Croissant Cokelat', kategori: Kategori.roti, harga: 25000,
      deskripsi: 'Croissant dengan isian cokelat leleh.', gambar: Gambar.croissant),
  Menu(id: 'roti-sobek', nama: 'Roti Sobek Susu', kategori: Kategori.roti, harga: 20000,
      deskripsi: 'Roti lembut seperti kapas, cocok untuk sarapan.', gambar: Gambar.roti),
  Menu(id: 'cinnamon-roll', nama: 'Cinnamon Roll', kategori: Kategori.roti, harga: 24000,
      deskripsi: 'Roti gulung kayu manis dengan glaze manis.', gambar: Gambar.rotiManis),

  // ---------- Kue ----------
  Menu(id: 'red-velvet', nama: 'Red Velvet Cake', kategori: Kategori.kue, harga: 32000,
      deskripsi: 'Sepotong kue red velvet dengan cream cheese.', gambar: Gambar.kue, populer: true),
  Menu(id: 'cheesecake', nama: 'Burnt Cheesecake', kategori: Kategori.kue, harga: 35000,
      deskripsi: 'Cheesecake gosong di luar, lumer di dalam.', gambar: Gambar.cheesecake),
  Menu(id: 'tiramisu', nama: 'Tiramisu', kategori: Kategori.kue, harga: 33000,
      deskripsi: 'Lapisan biskuit kopi dan krim mascarpone.', gambar: Gambar.kue),

  // ---------- Camilan ----------
  Menu(id: 'donat-gula', nama: 'Donat Gula', kategori: Kategori.camilan, harga: 12000,
      deskripsi: 'Donat empuk bertabur gula halus.', gambar: Gambar.donat),
  Menu(id: 'kukis-cokelat', nama: 'Kukis Choco Chip', kategori: Kategori.camilan, harga: 15000,
      deskripsi: 'Kukis renyah dengan cokelat chip melimpah.', gambar: Gambar.kukis),
];
