// =====================================================================
//  FOTO ASLI BAWAAN
//  Foto dari Unsplash (unsplash.com) — gratis dipakai, termasuk untuk
//  aplikasi, tanpa perlu izin. Dimuat dari internet saat aplikasi dibuka.
//
//  Urutan foto yang dipakai sebuah menu:
//    1. Link foto yang diisi admin (https://...)
//    2. File milikmu sendiri di assets/menu/<nama>.jpg
//    3. Foto bawaan di bawah ini
//    4. Ilustrasi gambar kode (kalau tidak ada internet)
// =====================================================================

String _u(String id, {int w = 600, int h = 600}) =>
    'https://images.unsplash.com/photo-$id?w=$w&h=$h&fit=crop&q=75&fm=jpg';

/// Foto per menu, kuncinya nama file foto menu (misal "latte.jpg").
final Map<String, String> fotoBawaan = {
  'cappuccino.jpg': _u('1572442388796-11668a67e53d'),
  'latte.jpg': _u('1534778101976-62847782c213'),
  'kopi-susu-aren.jpg': _u('1461023058943-07fcbe16d735'),
  'americano.jpg': _u('1514432324607-a09d9b4aefdd'),
  'mocha.jpg': _u('1509042239860-f550ce710b93'),
  'butter-latte.jpg': _u('1599398054066-846f28917f38'),
  'matcha-latte.jpg': _u('1515823064-d6e0c04616a7'),
  'cokelat.jpg': _u('1542990253-0d0f5be5f0ed'),
  'teh-melati.jpg': _u('1556679343-c7306c1976bc'),
  'croissant.jpg': _u('1549903072-7e6e0bedb7fb'),
  'pain-chocolat.jpg': _u('1530610476181-d83430b64dcd'),
  'roti-sobek.jpg': _u('1509440159596-0249088772ff'),
  'cinnamon-roll.jpg': _u('1509365465985-25d11c17e812'),
  'red-velvet.jpg': _u('1586788680434-30d324b2d46f'),
  'cheesecake.jpg': _u('1567171466295-4afa63d45416'),
  'tiramisu.jpg': _u('1571877227200-a0d98ea607e9'),
  'donat-gula.jpg': _u('1527515545081-5db817172677'),
  'sampul.jpg': _u('1554118811-1e0d58224f24', w: 1000, h: 900),
  'kukis-cokelat.jpg': _u('1499636136210-6f4ee915583e'),
};

/// Foto besar untuk halaman masuk (croissant & teh).
final String fotoKepala = _u('1549903072-7e6e0bedb7fb', w: 700, h: 700);

/// Foto untuk layar pembuka (latte art).
final String fotoPembuka = _u('1534778101976-62847782c213', w: 500, h: 500);

/// Foto untuk banner promo (kopi latte art).
final String fotoPromo = _u('1572442388796-11668a67e53d', w: 400, h: 400);

/// Foto suasana kafe.
final String fotoKafe = _u('1554118811-1e0d58224f24', w: 900, h: 600);
