import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/menu_awal.dart';
import '../models/akun.dart';
import '../models/menu.dart';
import '../models/pengaturan.dart';
import '../models/pesanan.dart';
import '../models/ulasan.dart';
import '../theme/app_theme.dart' show rupiah;
import '../widgets/ui_dasar.dart' show pesanGlobal;

// =====================================================================
//  DATA KAFE (Firestore, tersinkron langsung)
//    bb_menu/{id}            menu roti, kue, minuman
//    bb_pesanan/{id}         pesanan pembeli
//    bb_pengaturan/umum      profil kafe, ongkir, voucher
//    bb_pengaturan/nomor     penghitung nomor pesanan
//    bb_ulasan/{id}          bintang & komentar pembeli per menu
// =====================================================================

/// Satu pemberitahuan di dalam aplikasi (lonceng 🔔).
class Kabar {
  final String teks;
  final String pesananId;
  final DateTime waktu;
  Kabar(this.teks, this.pesananId) : waktu = DateTime.now();
}

class DataKafe extends ChangeNotifier {
  DataKafe._();
  static final DataKafe instance = DataKafe._();

  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _menu => _db.collection('bb_menu');
  CollectionReference<Map<String, dynamic>> get _pesanan => _db.collection('bb_pesanan');
  DocumentReference<Map<String, dynamic>> get _umum => _db.collection('bb_pengaturan').doc('umum');
  CollectionReference<Map<String, dynamic>> get _akun => _db.collection('bb_akun');
  CollectionReference<Map<String, dynamic>> get _ulasan => _db.collection('bb_ulasan');

  Pengaturan pengaturan = const Pengaturan();
  List<Menu> menu = [];
  List<Pesanan> pesanan = [];
  List<Ulasan> ulasan = [];
  bool siap = false;

  final List<Kabar> kabar = [];
  int belumDibaca = 0;
  void tandaiDibaca() {
    if (belumDibaca == 0) return;
    belumDibaca = 0;
    notifyListeners();
  }

  final Map<String, String> _jejak = {};
  final List<StreamSubscription> _sub = [];
  String? _uidAktif;
  Akun? _akunAktif;
  bool _sudahIsiMenu = false;
  int _cobaUlang = 0;
  bool _menungguUlang = false;

  bool get _admin => _akunAktif?.admin ?? false;

  // ------------------------------------------------------------------
  //  Mulai / berhenti mendengarkan data
  // ------------------------------------------------------------------
  void mulai(Akun akun) {
    final kunci = '${akun.uid}|${akun.peran}';
    if (_sub.isNotEmpty && _uidAktif == kunci) {
      _akunAktif = akun; // poin / favorit bisa berubah
      return;
    }
    berhenti();
    _akunAktif = akun;
    _uidAktif = kunci;
    final q = akun.admin
        ? _pesanan
        : akun.kurir
            // Kurir melihat semua pesanan antar: yang belum ada kurirnya
            // bisa ia ambil sendiri, dan yang sudah jadi tugasnya.
            ? _pesanan.where('cara', isEqualTo: CaraAmbil.antar)
            : _pesanan.where('uid', isEqualTo: akun.uid);

    _sub.add(_umum.snapshots().listen((d) {
      pengaturan = d.exists ? Pengaturan.dariMap(d.data()!) : const Pengaturan();
      notifyListeners();
    }, onError: _galat));

    _sub.add(_menu.snapshots().listen((s) {
      menu = s.docs.map((d) => Menu.dariMap(d.data(), id: d.id)).toList()
        ..sort((a, b) {
          final k = Kategori.semua.indexOf(a.kategori).compareTo(Kategori.semua.indexOf(b.kategori));
          return k != 0 ? k : a.nama.compareTo(b.nama);
        });
      if (menu.isEmpty && _admin && !_sudahIsiMenu && !s.metadata.isFromCache) {
        _sudahIsiMenu = true;
        isiMenuBawaan();
      }
      // Menu di database masih kosong: pembeli tetap melihat menu bawaan.
      if (menu.isEmpty && !_admin) menu = [...menuAwal];
      _cobaUlang = 0;
      notifyListeners();
    }, onError: _galat));

    // Ulasan semua menu. Kalau gagal (misal aturan belum di-Publish),
    // cukup dikosongkan; data lain tetap jalan.
    _sub.add(_ulasan.orderBy('dibuat', descending: true).limit(500).snapshots().listen((s) {
      ulasan = s.docs.map((d) => Ulasan.dariMap(d.data(), id: d.id)).toList();
      notifyListeners();
    }, onError: (Object _) {
      ulasan = [];
      notifyListeners();
    }));

    _sub.add(q.snapshots().listen((s) {
      pesanan = s.docs.map((d) => Pesanan.dariMap(d.data(), id: d.id)).toList()
        ..sort((a, b) => b.dibuat.compareTo(a.dibuat));
      _cekPerubahan(akun);
      siap = true;
      notifyListeners();
    }, onError: _galat));
  }

  void berhenti() {
    for (final s in _sub) {
      s.cancel();
    }
    _sub.clear();
    _akunAktif = null;
    _uidAktif = null;
    _jejak.clear();
    kabar.clear();
    belumDibaca = 0;
    pesanan = [];
    ulasan = [];
    siap = false;
  }

  /// Gagal memuat (misal akun baru belum tersimpan): coba lagi otomatis.
  void _galat(Object e) {
    final a = _akunAktif;
    if (a != null && _cobaUlang < 5) {
      if (_menungguUlang) return;
      _menungguUlang = true;
      _cobaUlang++;
      Future.delayed(Duration(seconds: _cobaUlang * 2), () {
        _menungguUlang = false;
        if (_akunAktif?.uid != a.uid) return;
        _uidAktif = null;
        mulai(a);
      });
      return;
    }
    pesanGlobal('Gagal memuat data: $e');
  }

  void _tulis(Future<void> f) {
    f.catchError((Object e) => pesanGlobal('Gagal menyimpan: $e'));
  }

  // ------------------------------------------------------------------
  //  Pemberitahuan saat status pesanan berubah
  // ------------------------------------------------------------------
  void _cekPerubahan(Akun akun) {
    final awal = !siap;
    final baru = <Kabar>[];
    for (final p in pesanan) {
      final jejak = '${p.status}|${p.klaimJumlah}|${p.kurirUid}';
      final lama = _jejak[p.id];
      _jejak[p.id] = jejak;
      if (awal || lama == jejak) continue;
      final teks = _teksKabar(p, akun, lama);
      if (teks != null) baru.add(Kabar(teks, p.id));
    }
    if (baru.isEmpty) return;
    kabar.insertAll(0, baru);
    if (kabar.length > 30) kabar.removeRange(30, kabar.length);
    belumDibaca += baru.length;
    pesanGlobal(baru.first.teks);
  }

  String? _teksKabar(Pesanan p, Akun akun, String? lama) {
    final bagian = lama?.split('|') ?? const <String>[];
    final statusLama = bagian.isNotEmpty ? bagian[0] : null;
    final klaimLama = bagian.length > 1 ? bagian[1] : null;
    final kurirLama = bagian.length > 2 ? bagian[2] : '';
    if (akun.kurir) {
      final punyaku = p.kurirUid == akun.uid;
      if (!punyaku && p.adaKurir) return null; // tugas kurir lain
      if (lama == null && p.aktif) return '🛵 Antaran baru ${p.kode} untuk ${p.nama}';
      if (!p.adaKurir && kurirLama.isNotEmpty) return null;
      if (punyaku && kurirLama != akun.uid && p.aktif) return '🛵 Kamu ditugaskan mengantar ${p.kode}';
      if (statusLama != p.status && p.status == StatusPesanan.siap) {
        return '📦 Pesanan ${p.kode} sudah siap, silakan diambil';
      }
      return null;
    }
    if (!akun.admin && kurirLama.isEmpty && p.adaKurir && p.aktif) {
      return '🛵 ${p.kurirNama} akan mengantar pesanan ${p.kode}';
    }
    if (akun.admin) {
      if (lama == null && p.status == StatusPesanan.baru) {
        return '🛎️ Pesanan baru ${p.kode} dari ${p.nama} · ${rupiah(p.total)}';
      }
      if (p.menungguKonfirmasi && klaimLama == '0') {
        return '💳 ${p.nama} sudah bayar ${rupiah(p.klaimJumlah)} lewat ${p.klaimMetode} (${p.kode})';
      }
      return null;
    }
    if (statusLama == p.status) return null;
    return switch (p.status) {
      StatusPesanan.disiapkan => '👩‍🍳 Pesanan ${p.kode} sedang disiapkan',
      StatusPesanan.siap => p.antar ? '📦 Pesanan ${p.kode} siap diantar' : '☕ Pesanan ${p.kode} siap diambil!',
      StatusPesanan.diantar => '🛵 Pesanan ${p.kode} sedang diantar',
      StatusPesanan.selesai => '✅ Pesanan ${p.kode} selesai. +${p.poinDidapat} poin!',
      StatusPesanan.batal => '❌ Pesanan ${p.kode} dibatalkan',
      _ => null,
    };
  }

  // ------------------------------------------------------------------
  //  Pesanan
  // ------------------------------------------------------------------
  Future<int> _ambilNomor() async {
    final ref = _db.collection('bb_pengaturan').doc('nomor');
    return _db.runTransaction<int>((tx) async {
      final d = await tx.get(ref);
      final n = (d.data()?['berikut'] as num?)?.toInt() ?? 1;
      tx.set(ref, {'berikut': n + 1});
      return n;
    }).timeout(const Duration(seconds: 8));
  }

  /// Pembeli membuat pesanan dari isi keranjang.
  Future<Pesanan> buatPesanan({
    required Akun pembeli,
    required List<ItemPesanan> items,
    required String cara,
    required String alamat,
    required String metode,
    required String catatan,
    Promo? promo,
    Hadiah? hadiah,
  }) async {
    final ref = _pesanan.doc();
    final nomor = await _ambilNomor();
    final p = Pesanan(
      id: ref.id,
      nomor: nomor,
      uid: pembeli.uid,
      nama: pembeli.nama,
      wa: pembeli.wa,
      items: items,
      cara: cara,
      alamat: cara == CaraAmbil.antar ? alamat.trim() : '',
      ongkir: cara == CaraAmbil.antar ? pengaturan.ongkir : 0,
      promoKode: promo?.kode ?? '',
      diskonPersen: promo?.persen ?? 0,
      potonganPoin: hadiah?.potongan ?? 0,
      poinDipakai: hadiah?.poin ?? 0,
      metode: metode,
      catatan: catatan.trim(),
      dibuat: DateTime.now(),
    );
    await ref.set(p.keMap());
    // Poin yang ditukar langsung dikurangi.
    if (hadiah != null) {
      _tulis(_akun.doc(pembeli.uid).update({'poin': FieldValue.increment(-hadiah.poin)}));
    }
    return p;
  }

  /// Admin mengubah status. Saat selesai, poin pembeli ditambahkan.
  void ubahStatus(Pesanan p, String status) {
    final data = <String, dynamic>{'status': status};
    if (status == StatusPesanan.batal && p.poinDipakai > 0 && p.status != StatusPesanan.batal) {
      _tulis(_akun.doc(p.uid).update({'poin': FieldValue.increment(p.poinDipakai)}));
    }
    if (status == StatusPesanan.selesai) {
      data['selesaiPada'] = DateTime.now().millisecondsSinceEpoch;
      if (!p.poinDiberikan) {
        data['poinDiberikan'] = true;
        _tulis(_akun.doc(p.uid).update({'poin': FieldValue.increment(p.poinDidapat)}));
      }
    }
    _tulis(_pesanan.doc(p.id).update(data));
  }

  // ------------------------------------------------------------------
  //  Kurir
  // ------------------------------------------------------------------

  /// Admin memilih kurir untuk pesanan antar ([k] null = lepas kurir).
  void tugaskanKurir(Pesanan p, Akun? k) => _tulis(_pesanan.doc(p.id).update({
        'kurirUid': k?.uid ?? '',
        'kurirNama': k?.nama ?? '',
        'kurirWa': k?.wa ?? '',
      }));

  // ------------------------------------------------------------------
  //  Ulasan
  // ------------------------------------------------------------------

  List<Ulasan> ulasanMenu(String menuId) => ulasan.where((u) => u.menuId == menuId).toList();

  NilaiMenu nilaiMenu(String menuId) => NilaiMenu.dari(ulasanMenu(menuId));

  bool sudahDiulas(Pesanan p) => ulasan.any((u) => u.pesananId == p.id && u.uid == _akunAktif?.uid);

  /// [isi]: menuId -> (bintang, komentar). Nilai pesanan ikut diisi
  /// (rata-rata bintang) supaya rekap admin tetap jalan.
  Future<void> kirimUlasan(Pesanan p, Map<String, (int, String)> isi) async {
    final a = _akunAktif!;
    final b = _db.batch();
    final namaMenu = {for (final i in p.items) i.menuId: i.nama};
    var total = 0;
    for (final e in isi.entries) {
      total += e.value.$1;
      final u = Ulasan(
        menuId: e.key,
        menuNama: namaMenu[e.key] ?? '',
        uid: a.uid,
        nama: a.nama,
        bintang: e.value.$1,
        komentar: e.value.$2.trim(),
        pesananId: p.id,
        dibuat: DateTime.now(),
      );
      b.set(_ulasan.doc('${p.id}_${e.key}'), u.keMap());
    }
    if (p.rating == 0 && isi.isNotEmpty) {
      b.update(_pesanan.doc(p.id), {'rating': (total / isi.length).round().clamp(1, 5)});
    }
    await b.commit();
  }

  // ------------------------------------------------------------------
  //  Data contoh (khusus admin): ulasan berlabel "Contoh"
  // ------------------------------------------------------------------

  static const _namaContoh = ['Rani', 'Dimas', 'Sari', 'Fajar', 'Ayu', 'Bima', 'Nadia', 'Yoga', 'Putri', 'Rizky'];
  static const _komentarContoh = {
    Kategori.kopi: [
      'Kopinya wangi, manisnya pas.',
      'Enak banget, bakal pesan lagi!',
      'Creamy dan nggak terlalu pahit.',
      'Sampai masih hangat, mantap.',
      '',
    ],
    Kategori.nonKopi: [
      'Seger dan nggak bikin eneg.',
      'Rasanya kerasa banget, suka!',
      'Pas buat sore-sore.',
      '',
    ],
    Kategori.roti: [
      'Masih hangat waktu sampai!',
      'Lembut dan buttery banget.',
      'Renyah di luar, lembut di dalam.',
      '',
    ],
    Kategori.kue: [
      'Manisnya pas, teksturnya lembut.',
      'Cocok buat teman ngopi.',
      'Potongannya besar, worth it.',
      '',
    ],
    Kategori.camilan: [
      'Renyah, porsinya pas.',
      'Enak buat ngemil sambil kerja.',
      '',
    ],
  };

  bool get adaDataContoh => ulasan.any((u) => u.contoh);

  /// Admin membalas ulasan ([teks] kosong = hapus balasan).
  Future<void> balasUlasan(Ulasan u, String teks) => _ulasan.doc(u.id).update({
        'balasan': teks.trim(),
        'dibalasPada': DateTime.now().millisecondsSinceEpoch,
      });

  int get ulasanBelumDibalas => ulasan.where((u) => !u.sudahDibalas && !u.contoh).length;

  /// Mengisi 3–6 ulasan contoh per menu.
  Future<void> isiDataContoh() async {
    final b = _db.batch();
    final sekarang = DateTime.now();
    const bintang = [5, 5, 4, 5, 4, 5, 3, 5];
    for (final (mi, m) in menu.indexed) {
      final komentar = _komentarContoh[m.kategori] ?? const ['Enak!', ''];
      final jumlah = 3 + (m.nama.length + mi) % 4;
      for (var i = 0; i < jumlah; i++) {
        final u = Ulasan(
          menuId: m.id,
          menuNama: m.nama,
          uid: 'contoh',
          nama: _namaContoh[(mi * 3 + i) % _namaContoh.length],
          bintang: bintang[(mi + i) % bintang.length],
          komentar: komentar[(mi + i) % komentar.length],
          pesananId: 'contoh',
          dibuat: sekarang.subtract(Duration(days: 1 + (mi * 7 + i * 5) % 50, hours: i * 3)),
          contoh: true,
        );
        b.set(_ulasan.doc('contoh_${m.id}_$i'), u.keMap());
      }
    }
    await b.commit();
  }

  /// Menghapus semua ulasan contoh.
  Future<void> hapusDataContoh() async {
    final s = await _ulasan.where('contoh', isEqualTo: true).get();
    final b = _db.batch();
    for (final d in s.docs) {
      b.delete(d.reference);
    }
    await b.commit();
  }

  /// Kurir mengambil sendiri antaran yang belum ada kurirnya.
  Future<void> kurirKlaim(Pesanan p) {
    final a = _akunAktif!;
    return _pesanan.doc(p.id).update({'kurirUid': a.uid, 'kurirNama': a.nama, 'kurirWa': a.wa});
  }

  /// Kurir mengambil pesanan di kafe dan mulai mengantar.
  Future<void> kurirAmbil(Pesanan p) => _pesanan.doc(p.id).update({
        'status': StatusPesanan.diantar,
        'diambilPada': DateTime.now().millisecondsSinceEpoch,
      });

  /// Kurir menandai pesanan sudah sampai. Poin pembeli ditambahkan
  /// dalam penulisan yang sama supaya aturan keamanan bisa memeriksanya.
  Future<void> kurirSampai(Pesanan p) async {
    final b = _db.batch();
    b.update(_pesanan.doc(p.id), {
      'status': StatusPesanan.selesai,
      'selesaiPada': DateTime.now().millisecondsSinceEpoch,
      'poinDiberikan': true,
      if (p.metode == MetodeBayar.tunai) 'lunas': true,
    });
    if (!p.poinDiberikan && p.poinDidapat > 0) {
      b.update(_akun.doc(p.uid), {'poin': FieldValue.increment(p.poinDidapat), 'poinPesanan': p.id});
    }
    await b.commit();
  }

  /// Pembeli membatalkan pesanan yang belum diproses. Poin dikembalikan.
  Future<void> batalkan(Pesanan p) async {
    // Dikirim bersamaan supaya aturan keamanan bisa memastikan poin yang
    // dikembalikan sama persis dengan poin yang dipakai pesanan ini.
    final b = _db.batch();
    b.update(_pesanan.doc(p.id), {'status': StatusPesanan.batal});
    if (p.poinDipakai > 0) {
      b.update(_akun.doc(p.uid), {'poin': FieldValue.increment(p.poinDipakai), 'refundPesanan': p.id});
    }
    await b.commit();
  }

  void tandaiLunas(Pesanan p, bool lunas) =>
      _tulis(_pesanan.doc(p.id).update({'lunas': lunas, 'klaimJumlah': 0, 'klaimMetode': ''}));

  Future<void> klaimBayar(Pesanan p, String metode) => _pesanan.doc(p.id).update({
        'klaimMetode': metode,
        'klaimJumlah': p.total,
        'klaimPada': DateTime.now().millisecondsSinceEpoch,
      });

  void tolakKlaim(Pesanan p) => _tulis(_pesanan.doc(p.id).update({'klaimJumlah': 0, 'klaimMetode': ''}));

  Future<void> beriNilai(Pesanan p, int bintang) =>
      _pesanan.doc(p.id).update({'rating': bintang.clamp(1, 5)});

  List<Pesanan> pesananAntara(DateTime mulai, DateTime akhir) => pesanan
      .where((p) => p.status != StatusPesanan.batal && !p.dibuat.isBefore(mulai) && p.dibuat.isBefore(akhir))
      .toList();

  // ------------------------------------------------------------------
  //  Menu & pengaturan (admin)
  // ------------------------------------------------------------------
  Future<void> isiMenuBawaan() async {
    final b = _db.batch();
    for (final m in menuAwal) {
      b.set(_menu.doc(m.id), m.keMap());
    }
    await b.commit();
  }

  void simpanMenu(Menu m) {
    final id = m.id.isEmpty ? _menu.doc().id : m.id;
    _tulis(_menu.doc(id).set(m.keMap()));
  }

  void hapusMenu(Menu m) => _tulis(_menu.doc(m.id).delete());

  void simpanPengaturan(Pengaturan p) => _tulis(_umum.set(p.keMap()));

  Menu? cariMenu(String id) {
    for (final m in menu) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Menu terlaris (dari pesanan yang tidak batal).
  List<(String, int)> terlaris(List<Pesanan> daftar) {
    final hitung = <String, int>{};
    for (final p in daftar) {
      for (final i in p.items) {
        hitung[i.nama] = (hitung[i.nama] ?? 0) + i.jumlah;
      }
    }
    final hasil = hitung.entries.map((e) => (e.key, e.value)).toList()..sort((a, b) => b.$2.compareTo(a.$2));
    return hasil;
  }
}
