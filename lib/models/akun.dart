import 'package:cloud_firestore/cloud_firestore.dart';

// =====================================================================
//  AKUN BUTTER & BEAN
//  Disimpan di Firestore: bb_akun/{uid}
// =====================================================================

class Peran {
  static const pembeli = 'pembeli';
  static const admin = 'admin';
  static const kurir = 'kurir';
  static const nonaktif = 'nonaktif';
  static const bisaDipilih = [pembeli, kurir, admin, nonaktif];

  static String label(String p) => switch (p) {
        admin => 'Admin',
        kurir => 'Kurir',
        nonaktif => 'Nonaktif',
        _ => 'Pembeli',
      };
}

class Akun {
  final String uid;
  final String nama;
  final String email;
  final String peran;
  final String wa;
  final String alamat;

  /// Poin hadiah (1 poin tiap belanja Rp1.000).
  final int poin;

  /// Id menu favorit.
  final List<String> favorit;

  const Akun({
    required this.uid,
    required this.nama,
    required this.email,
    this.peran = Peran.pembeli,
    this.wa = '',
    this.alamat = '',
    this.poin = 0,
    this.favorit = const [],
  });

  bool get admin => peran == Peran.admin;
  bool get kurir => peran == Peran.kurir;
  bool get nonaktif => peran == Peran.nonaktif;
  bool get pembeli => !admin && !nonaktif && !kurir;

  String get inisial => nama.trim().isEmpty ? '?' : nama.trim()[0].toUpperCase();
  String get namaDepan => nama.trim().split(' ').first;

  factory Akun.dariDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Akun(
      uid: d.id,
      nama: m['nama'] as String? ?? '',
      email: m['email'] as String? ?? '',
      peran: m['peran'] as String? ?? Peran.pembeli,
      wa: m['wa'] as String? ?? '',
      alamat: m['alamat'] as String? ?? '',
      poin: (m['poin'] as num?)?.toInt() ?? 0,
      favorit: List<String>.from(m['favorit'] as List? ?? const []),
    );
  }
}
