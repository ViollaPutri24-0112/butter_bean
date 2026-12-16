// =====================================================================
//  PESANAN
//  Disimpan di Firestore: bb_pesanan/{id}
//
//  Alur:  baru -> disiapkan -> siap -> (diantar) -> selesai
//         (atau batal)
// =====================================================================

class StatusPesanan {
  static const baru = 'baru';
  static const disiapkan = 'disiapkan';
  static const siap = 'siap';
  static const diantar = 'diantar';
  static const selesai = 'selesai';
  static const batal = 'batal';

  static String label(String s, {bool antar = false}) => switch (s) {
        baru => 'Pesanan masuk',
        disiapkan => 'Sedang disiapkan',
        siap => antar ? 'Siap diantar' : 'Siap diambil',
        diantar => 'Sedang diantar',
        selesai => 'Selesai',
        batal => 'Dibatalkan',
        _ => s,
      };
}

class CaraAmbil {
  static const ambil = 'ambil';
  static const antar = 'antar';
}

class MetodeBayar {
  static const tunai = 'Tunai';
  static const qris = 'QRIS';
  static const transfer = 'Transfer';
  static const ewallet = 'E-wallet';
  static const semua = [tunai, qris, transfer, ewallet];

  static const bank = ['BCA', 'BRI', 'Mandiri', 'BNI', 'BSI'];
  static const dompet = ['GoPay', 'OVO', 'DANA', 'ShopeePay', 'LinkAja'];

  /// "Transfer BCA" -> Transfer, "E-wallet DANA" -> E-wallet.
  static String kategori(String rencana) {
    final r = rencana.trim();
    if (r.startsWith(transfer) || bank.contains(r)) return transfer;
    if (r.startsWith(ewallet) || dompet.any(r.contains)) return ewallet;
    if (r.startsWith(qris)) return qris;
    return tunai;
  }
}

/// Satu baris di keranjang / pesanan.
class ItemPesanan {
  final String menuId;
  final String nama;
  final String gambar;
  final String foto;

  /// Harga satu porsi, sudah termasuk tambahan (ukuran, susu, ekstra).
  final int harga;
  final int jumlah;

  /// Ringkasan pilihan, misal "M · Oat · Kurang manis · Extra shot".
  final String pilihan;
  final String catatan;

  const ItemPesanan({
    required this.menuId,
    required this.nama,
    required this.gambar,
    this.foto = '',
    required this.harga,
    required this.jumlah,
    this.pilihan = '',
    this.catatan = '',
  });

  int get subtotal => harga * jumlah;

  /// Dua item dianggap sama kalau menu & pilihannya sama (jumlahnya digabung).
  String get kunci => '$menuId|$pilihan|$catatan';

  ItemPesanan dengan({int? jumlah}) => ItemPesanan(
        menuId: menuId,
        nama: nama,
        gambar: gambar,
        foto: foto,
        harga: harga,
        jumlah: jumlah ?? this.jumlah,
        pilihan: pilihan,
        catatan: catatan,
      );

  Map<String, dynamic> keMap() => {
        'menuId': menuId,
        'nama': nama,
        'gambar': gambar,
        'foto': foto,
        'harga': harga,
        'jumlah': jumlah,
        'pilihan': pilihan,
        'catatan': catatan,
      };

  factory ItemPesanan.dariMap(Map<String, dynamic> m) => ItemPesanan(
        menuId: m['menuId'] as String? ?? '',
        nama: m['nama'] as String? ?? '',
        gambar: m['gambar'] as String? ?? '',
        foto: m['foto'] as String? ?? '',
        harga: (m['harga'] as num?)?.toInt() ?? 0,
        jumlah: (m['jumlah'] as num?)?.toInt() ?? 1,
        pilihan: m['pilihan'] as String? ?? '',
        catatan: m['catatan'] as String? ?? '',
      );
}

class Pesanan {
  final String id;
  final int nomor;
  final String uid;
  final String nama;
  final String wa;
  final List<ItemPesanan> items;

  final String cara; // ambil / antar
  final String alamat;
  final int ongkir;

  final String promoKode;
  final int diskonPersen;

  /// Potongan dari tukar poin (rupiah) & poin yang dipakai.
  final int potonganPoin;
  final int poinDipakai;

  final String metode; // misal "QRIS", "Transfer BCA", "Tunai"
  final bool lunas;
  final String klaimMetode;
  final int klaimJumlah;

  final String status;
  final String catatan;
  final DateTime dibuat;
  final DateTime? selesaiPada;
  final bool poinDiberikan;
  final int rating;

  /// Kurir yang ditugaskan admin (kosong = belum ada).
  final String kurirUid;
  final String kurirNama;
  final String kurirWa;
  final DateTime? diambilPada;

  const Pesanan({
    required this.id,
    required this.nomor,
    required this.uid,
    required this.nama,
    required this.wa,
    required this.items,
    required this.cara,
    this.alamat = '',
    this.ongkir = 0,
    this.promoKode = '',
    this.diskonPersen = 0,
    this.potonganPoin = 0,
    this.poinDipakai = 0,
    this.metode = MetodeBayar.tunai,
    this.lunas = false,
    this.klaimMetode = '',
    this.klaimJumlah = 0,
    this.status = StatusPesanan.baru,
    this.catatan = '',
    required this.dibuat,
    this.selesaiPada,
    this.poinDiberikan = false,
    this.rating = 0,
    this.kurirUid = '',
    this.kurirNama = '',
    this.kurirWa = '',
    this.diambilPada,
  });

  bool get adaKurir => kurirUid.isNotEmpty;
  bool get bayarDiTempat => metode == MetodeBayar.tunai && !lunas;

  String get kode => '#BB${nomor.toString().padLeft(4, '0')}';
  bool get antar => cara == CaraAmbil.antar;
  int get jumlahItem => items.fold(0, (a, i) => a + i.jumlah);
  int get subtotal => items.fold(0, (a, i) => a + i.subtotal);
  int get diskon => (subtotal * diskonPersen / 100).round();
  int get total {
    final t = subtotal - diskon - potonganPoin + ongkir;
    return t < 0 ? 0 : t;
  }
  bool get aktif => status != StatusPesanan.selesai && status != StatusPesanan.batal;
  bool get menungguKonfirmasi => klaimJumlah > 0 && !lunas;
  String get labelStatus => StatusPesanan.label(status, antar: antar);

  /// Poin yang didapat: 1 poin tiap Rp1.000 yang dibayar.
  int get poinDidapat => total ~/ 1000;

  /// Perkiraan menit sampai siap / tiba.
  int get perkiraanMenit => switch (status) {
        StatusPesanan.baru => antar ? 30 : 15,
        StatusPesanan.disiapkan => antar ? 22 : 8,
        StatusPesanan.siap => antar ? 15 : 0,
        StatusPesanan.diantar => 8,
        _ => 0,
      };

  Map<String, dynamic> keMap() => {
        'nomor': nomor,
        'uid': uid,
        'nama': nama,
        'wa': wa,
        'items': items.map((i) => i.keMap()).toList(),
        'cara': cara,
        'alamat': alamat,
        'ongkir': ongkir,
        'promoKode': promoKode,
        'diskonPersen': diskonPersen,
        'potonganPoin': potonganPoin,
        'poinDipakai': poinDipakai,
        'metode': metode,
        'lunas': lunas,
        'klaimMetode': klaimMetode,
        'klaimJumlah': klaimJumlah,
        'status': status,
        'catatan': catatan,
        'dibuat': dibuat.millisecondsSinceEpoch,
        'selesaiPada': selesaiPada?.millisecondsSinceEpoch,
        'poinDiberikan': poinDiberikan,
        'rating': rating,
        'kurirUid': kurirUid,
        'kurirNama': kurirNama,
        'kurirWa': kurirWa,
        'diambilPada': diambilPada?.millisecondsSinceEpoch,
      };

  factory Pesanan.dariMap(Map<String, dynamic> m, {required String id}) {
    DateTime? waktu(Object? v) => v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;
    return Pesanan(
      id: id,
      nomor: (m['nomor'] as num?)?.toInt() ?? 0,
      uid: m['uid'] as String? ?? '',
      nama: m['nama'] as String? ?? '',
      wa: m['wa'] as String? ?? '',
      items: (m['items'] as List? ?? const [])
          .map((e) => ItemPesanan.dariMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      cara: m['cara'] as String? ?? CaraAmbil.ambil,
      alamat: m['alamat'] as String? ?? '',
      ongkir: (m['ongkir'] as num?)?.toInt() ?? 0,
      promoKode: m['promoKode'] as String? ?? '',
      diskonPersen: (m['diskonPersen'] as num?)?.toInt() ?? 0,
      potonganPoin: (m['potonganPoin'] as num?)?.toInt() ?? 0,
      poinDipakai: (m['poinDipakai'] as num?)?.toInt() ?? 0,
      metode: m['metode'] as String? ?? MetodeBayar.tunai,
      lunas: m['lunas'] as bool? ?? false,
      klaimMetode: m['klaimMetode'] as String? ?? '',
      klaimJumlah: (m['klaimJumlah'] as num?)?.toInt() ?? 0,
      status: m['status'] as String? ?? StatusPesanan.baru,
      catatan: m['catatan'] as String? ?? '',
      dibuat: waktu(m['dibuat']) ?? DateTime.now(),
      selesaiPada: waktu(m['selesaiPada']),
      poinDiberikan: m['poinDiberikan'] as bool? ?? false,
      rating: (m['rating'] as num?)?.toInt() ?? 0,
      kurirUid: m['kurirUid'] as String? ?? '',
      kurirNama: m['kurirNama'] as String? ?? '',
      kurirWa: m['kurirWa'] as String? ?? '',
      diambilPada: waktu(m['diambilPada']),
    );
  }
}
