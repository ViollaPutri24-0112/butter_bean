// =====================================================================
//  ULASAN MENU (seperti penilaian produk di Shopee)
//  Disimpan di bb_ulasan/{pesananId}_{menuId}: satu ulasan per menu
//  per pesanan, hanya dari pembeli yang pesanannya sudah selesai.
// =====================================================================

class Ulasan {
  final String id;
  final String menuId;
  final String menuNama;
  final String uid;
  final String nama;
  final int bintang;
  final String komentar;
  final String pesananId;
  final DateTime dibuat;

  /// Ulasan contoh dari tombol admin "Isi data contoh" (diberi label).
  final bool contoh;

  /// Balasan kafe ("Respon Penjual" seperti di Shopee).
  final String balasan;
  final DateTime? dibalasPada;

  const Ulasan({
    this.id = '',
    required this.menuId,
    required this.menuNama,
    required this.uid,
    required this.nama,
    required this.bintang,
    this.komentar = '',
    required this.pesananId,
    required this.dibuat,
    this.contoh = false,
    this.balasan = '',
    this.dibalasPada,
  });

  bool get sudahDibalas => balasan.trim().isNotEmpty;

  /// Nama disamarkan seperti di Shopee: "gina" -> "g***a".
  String get namaSamar {
    final n = nama.trim();
    if (n.isEmpty) return 'Pembeli';
    if (n.length <= 2) return '${n[0]}***';
    return '${n[0]}***${n[n.length - 1]}';
  }

  Map<String, dynamic> keMap() => {
        'menuId': menuId,
        'menuNama': menuNama,
        'uid': uid,
        'nama': nama,
        'bintang': bintang,
        'komentar': komentar,
        'pesananId': pesananId,
        'dibuat': dibuat.millisecondsSinceEpoch,
        if (contoh) 'contoh': true,
        if (balasan.isNotEmpty) 'balasan': balasan,
      };

  factory Ulasan.dariMap(Map<String, dynamic> m, {required String id}) => Ulasan(
        id: id,
        menuId: m['menuId'] as String? ?? '',
        menuNama: m['menuNama'] as String? ?? '',
        uid: m['uid'] as String? ?? '',
        nama: m['nama'] as String? ?? '',
        bintang: ((m['bintang'] as num?)?.toInt() ?? 5).clamp(1, 5),
        komentar: m['komentar'] as String? ?? '',
        pesananId: m['pesananId'] as String? ?? '',
        dibuat: DateTime.fromMillisecondsSinceEpoch((m['dibuat'] as num?)?.toInt() ?? 0),
        contoh: m['contoh'] as bool? ?? false,
        balasan: m['balasan'] as String? ?? '',
        dibalasPada: (m['dibalasPada'] as num?) == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch((m['dibalasPada'] as num).toInt()),
      );
}

/// Ringkasan nilai satu menu.
class NilaiMenu {
  final double rata;
  final int jumlah;

  /// jumlahPer[0] = bintang 1 ... jumlahPer[4] = bintang 5
  final List<int> jumlahPer;
  const NilaiMenu(this.rata, this.jumlah, this.jumlahPer);

  static const kosong = NilaiMenu(0, 0, [0, 0, 0, 0, 0]);

  factory NilaiMenu.dari(List<Ulasan> u) {
    if (u.isEmpty) return kosong;
    final per = [0, 0, 0, 0, 0];
    var total = 0;
    for (final x in u) {
      per[x.bintang - 1]++;
      total += x.bintang;
    }
    return NilaiMenu(total / u.length, u.length, per);
  }

  String get rataTeks => rata.toStringAsFixed(1).replaceAll('.', ',');
}
