// =====================================================================
//  MENU (roti, kue, kopi, minuman)
//  Disimpan di Firestore: bb_menu/{id}
// =====================================================================

class Kategori {
  static const kopi = 'Kopi';
  static const nonKopi = 'Non-kopi';
  static const roti = 'Roti';
  static const kue = 'Kue';
  static const camilan = 'Camilan';
  static const semua = [kopi, nonKopi, roti, kue, camilan];

  /// Minuman bisa diatur ukuran, susu, gula, dll.
  static bool minuman(String k) => k == kopi || k == nonKopi;
}

/// Gambar ilustrasi yang tersedia (digambar dengan kode, lihat ilustrasi_menu.dart).
class Gambar {
  static const kopiPanas = 'kopi_panas';
  static const kopiSusu = 'kopi_susu';
  static const esKopi = 'es_kopi';
  static const espresso = 'espresso';
  static const matcha = 'matcha';
  static const cokelat = 'cokelat';
  static const teh = 'teh';
  static const croissant = 'croissant';
  static const roti = 'roti';
  static const rotiManis = 'roti_manis';
  static const kue = 'kue';
  static const cheesecake = 'cheesecake';
  static const donat = 'donat';
  static const kukis = 'kukis';
  static const semua = [
    kopiPanas, kopiSusu, esKopi, espresso, matcha, cokelat, teh,
    croissant, roti, rotiManis, kue, cheesecake, donat, kukis,
  ];
}

class Menu {
  final String id;
  final String nama;
  final String kategori;
  final int harga;
  final String deskripsi;
  final String gambar;

  /// Foto asli (opsional):
  ///  - link internet, misal https://images.unsplash.com/...  atau
  ///  - nama file di folder assets/menu/, misal "latte.jpg".
  /// Kalau kosong / gagal dimuat, yang tampil ilustrasi [gambar].
  final String foto;
  final bool populer;
  final bool tersedia;

  /// Jumlah stok yang ditampilkan di kartu menu (0 = tidak ditampilkan).
  final int stok;

  const Menu({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    this.deskripsi = '',
    this.gambar = Gambar.kopiPanas,
    this.foto = '',
    this.populer = false,
    this.tersedia = true,
    this.stok = 0,
  });

  bool get minuman => Kategori.minuman(kategori);

  Map<String, dynamic> keMap() => {
        'nama': nama,
        'kategori': kategori,
        'harga': harga,
        'deskripsi': deskripsi,
        'gambar': gambar,
        'foto': foto,
        'populer': populer,
        'tersedia': tersedia,
        'stok': stok,
      };

  factory Menu.dariMap(Map<String, dynamic> m, {required String id}) => Menu(
        id: id,
        nama: m['nama'] as String? ?? '',
        kategori: m['kategori'] as String? ?? Kategori.kopi,
        harga: (m['harga'] as num?)?.toInt() ?? 0,
        deskripsi: m['deskripsi'] as String? ?? '',
        gambar: m['gambar'] as String? ?? Gambar.kopiPanas,
        // Menu lama yang belum punya kolom foto: coba file assets/menu/<id>.jpg
        foto: m['foto'] as String? ?? '$id.jpg',
        populer: m['populer'] as bool? ?? false,
        tersedia: m['tersedia'] as bool? ?? true,
        stok: (m['stok'] as num?)?.toInt() ?? 0,
      );

  Menu salin({
    String? nama,
    String? kategori,
    int? harga,
    String? deskripsi,
    String? gambar,
    String? foto,
    bool? populer,
    bool? tersedia,
    int? stok,
  }) =>
      Menu(
        id: id,
        nama: nama ?? this.nama,
        kategori: kategori ?? this.kategori,
        harga: harga ?? this.harga,
        deskripsi: deskripsi ?? this.deskripsi,
        gambar: gambar ?? this.gambar,
        foto: foto ?? this.foto,
        populer: populer ?? this.populer,
        tersedia: tersedia ?? this.tersedia,
        stok: stok ?? this.stok,
      );
}

/// Pilihan kustom minuman (ukuran, susu, gula, es, ekstra).
class Kustom {
  static const ukuran = [('S', 0), ('M', 4000), ('L', 8000)];
  static const susu = [('Susu biasa', 0), ('Oat', 6000), ('Almond', 6000), ('Tanpa susu', 0)];
  static const gula = ['Normal', 'Kurang manis', 'Tanpa gula'];
  static const es = ['Panas', 'Es normal', 'Es sedikit'];
  static const ekstra = [('Extra shot', 5000), ('Sirup vanila', 4000), ('Whipped cream', 4000)];

  /// Pilihan untuk roti & kue.
  static const sajian = ['Biasa', 'Dihangatkan'];
}
