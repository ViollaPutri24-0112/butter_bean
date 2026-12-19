// =====================================================================
//  PENGATURAN KAFE (dokumen bb_pengaturan/umum)
// =====================================================================

/// Voucher: potongan persen dari harga menu (ongkir tidak dipotong).
class Promo {
  final String kode;
  final int persen;

  /// Minimal belanja supaya voucher bisa dipakai (0 = tanpa minimal).
  final int minimal;
  const Promo(this.kode, this.persen, {this.minimal = 0});

  bool bisaDipakai(int belanja) => belanja >= minimal;

  Map<String, dynamic> keMap() => {'kode': kode, 'persen': persen, 'minimal': minimal};
  factory Promo.dariMap(Map<String, dynamic> m) => Promo(
        (m['kode'] as String? ?? '').toUpperCase(),
        (m['persen'] as num?)?.toInt() ?? 0,
        minimal: (m['minimal'] as num?)?.toInt() ?? 0,
      );
}

/// Hadiah yang bisa ditukar dengan poin.
class Hadiah {
  final String nama;
  final int poin;

  /// Potongan rupiah saat dipakai di keranjang.
  final int potongan;
  const Hadiah(this.nama, this.poin, this.potongan);
}

class Pengaturan {
  final String namaKafe;
  final String waUsaha;
  final String alamat;
  final String jamBuka;
  final int ongkir;
  final List<Promo> daftarPromo;

  /// Admin menutup kafe sementara (misal libur), di luar jam buka.
  final bool tutupSementara;

  const Pengaturan({
    this.namaKafe = 'Butter & Bean',
    this.waUsaha = '',
    this.alamat = '',
    this.jamBuka = '07.00 – 21.00',
    this.ongkir = 8000,
    this.daftarPromo = const [
      Promo('PAGIHANGAT', 15),
      Promo('BUTTER20', 20, minimal: 50000),
      Promo('NGOPIBARENG', 25, minimal: 100000),
    ],
    this.tutupSementara = false,
  });

  /// Jam buka & tutup dalam menit dari teks seperti "07.00 – 21.00".
  /// null kalau teksnya tidak terbaca (dianggap selalu buka).
  (int, int)? get rentangBuka {
    final m = RegExp(r'(\d{1,2})[.:](\d{2})\D+(\d{1,2})[.:](\d{2})').firstMatch(jamBuka);
    if (m == null) return null;
    int g(int i) => int.parse(m.group(i)!);
    return (g(1) * 60 + g(2), g(3) * 60 + g(4));
  }

  /// Apakah kafe buka pada waktu [t] (jam di HP/laptop pembeli).
  bool bukaPada(DateTime t) {
    if (tutupSementara) return false;
    final r = rentangBuka;
    if (r == null) return true;
    final n = t.hour * 60 + t.minute;
    final (buka, tutup) = r;
    return buka <= tutup ? (n >= buka && n < tutup) : (n >= buka || n < tutup);
  }

  bool get bukaSekarang => bukaPada(DateTime.now());

  /// "07.00" — jam buka berikutnya, untuk tulisan "Buka lagi pukul ...".
  String get jamBukaLagi {
    final r = rentangBuka;
    if (r == null) return '';
    String dua(int x) => x.toString().padLeft(2, '0');
    return '${dua(r.$1 ~/ 60)}.${dua(r.$1 % 60)}';
  }

  /// Hadiah poin (tetap, sama untuk semua).
  static const daftarHadiah = [
    Hadiah('Potongan Rp5.000', 50, 5000),
    Hadiah('Potongan Rp12.000', 100, 12000),
    Hadiah('Potongan Rp30.000', 200, 30000),
  ];

  Promo? promo(String kode) {
    final k = kode.trim().toUpperCase();
    for (final p in daftarPromo) {
      if (p.kode == k) return p;
    }
    return null;
  }

  Pengaturan salin({
    String? namaKafe,
    String? waUsaha,
    String? alamat,
    String? jamBuka,
    int? ongkir,
    List<Promo>? daftarPromo,
    bool? tutupSementara,
  }) =>
      Pengaturan(
        namaKafe: namaKafe ?? this.namaKafe,
        waUsaha: waUsaha ?? this.waUsaha,
        alamat: alamat ?? this.alamat,
        jamBuka: jamBuka ?? this.jamBuka,
        ongkir: ongkir ?? this.ongkir,
        daftarPromo: daftarPromo ?? this.daftarPromo,
        tutupSementara: tutupSementara ?? this.tutupSementara,
      );

  Map<String, dynamic> keMap() => {
        'namaKafe': namaKafe,
        'waUsaha': waUsaha,
        'alamat': alamat,
        'jamBuka': jamBuka,
        'ongkir': ongkir,
        'daftarPromo': daftarPromo.map((p) => p.keMap()).toList(),
        'tutupSementara': tutupSementara,
      };

  factory Pengaturan.dariMap(Map<String, dynamic> m) {
    const d = Pengaturan();
    return Pengaturan(
      namaKafe: m['namaKafe'] as String? ?? d.namaKafe,
      waUsaha: m['waUsaha'] as String? ?? d.waUsaha,
      alamat: m['alamat'] as String? ?? d.alamat,
      jamBuka: m['jamBuka'] as String? ?? d.jamBuka,
      ongkir: (m['ongkir'] as num?)?.toInt() ?? d.ongkir,
      daftarPromo: m['daftarPromo'] is List
          ? (m['daftarPromo'] as List)
              .map((e) => Promo.dariMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : d.daftarPromo,
      tutupSementara: m['tutupSementara'] as bool? ?? false,
    );
  }
}
