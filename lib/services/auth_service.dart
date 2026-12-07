import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/akun.dart';
import 'data_kafe.dart';

// =====================================================================
//  AKUN & LOGIN
//  Memakai proyek Firebase yang sama dengan KILAP, tapi data akun
//  Butter & Bean terpisah di koleksi bb_akun.
//
//  - Akun baru otomatis jadi PEMBELI.
//  - Pemilik KILAP otomatis jadi ADMIN Butter & Bean (tidak perlu
//    mengubah apa pun di Firebase Console).
// =====================================================================

class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  User? user;
  Akun? akun;
  bool memuat = true;

  StreamSubscription<User?>? _subAuth;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subAkun;

  static CollectionReference<Map<String, dynamic>> get _akun =>
      FirebaseFirestore.instance.collection('bb_akun');

  void mulai() {
    _subAuth ??= FirebaseAuth.instance.authStateChanges().listen((u) {
      user = u;
      _subAkun?.cancel();
      akun = null;
      if (u == null) {
        DataKafe.instance.berhenti();
        memuat = false;
        notifyListeners();
        return;
      }
      memuat = true;
      notifyListeners();
      _subAkun = _akun.doc(u.uid).snapshots(includeMetadataChanges: true).listen((d) async {
        // Tunggu sampai data akun benar-benar tersimpan di server,
        // supaya menu & pesanan tidak ditolak aturan keamanan.
        if (d.metadata.hasPendingWrites) return;
        if (!d.exists) {
          // Pertama kali masuk Butter & Bean (misal akun dari KILAP / Google).
          await _buatDataAkun(u);
          return;
        }
        akun = Akun.dariDoc(d);
        memuat = false;
        final a = akun!;
        if (a.nonaktif) {
          DataKafe.instance.berhenti();
        } else {
          DataKafe.instance.mulai(a);
        }
        notifyListeners();
      }, onError: (Object e) {
        memuat = false;
        notifyListeners();
      });
    });
  }

  bool _sedangMembuat = false;

  /// Buat data akun Butter & Bean. Pemilik KILAP langsung jadi admin.
  Future<void> _buatDataAkun(User u, {String? nama}) async {
    if (_sedangMembuat) return;
    _sedangMembuat = true;
    try {
      var peran = Peran.pembeli;
      try {
        final kilap = await FirebaseFirestore.instance.collection('users').doc(u.uid).get();
        if (kilap.data()?['peran'] == 'pemilik') peran = Peran.admin;
      } catch (_) {}
      final n = (nama ?? u.displayName ?? '').trim();
      await _akun.doc(u.uid).set({
        'nama': n.isEmpty ? (u.email ?? 'Pembeli').split('@').first : n,
        'email': u.email ?? '',
        'peran': peran,
        'poin': 0,
        'favorit': <String>[],
        'dibuat': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      memuat = false;
      notifyListeners();
    } finally {
      _sedangMembuat = false;
    }
  }

  static String? cekIsian(String email, String sandi, {String? nama}) {
    if (nama != null && nama.trim().length < 2) return 'Nama wajib diisi.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())) {
      return 'Format email belum benar.';
    }
    if (sandi.length < 6) return 'Kata sandi minimal 6 karakter.';
    return null;
  }

  Future<String?> masuk(String email, String sandi) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.trim(), password: sandi);
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal masuk: $e';
    }
  }

  Future<String?> daftar(String nama, String email, String sandi) async {
    try {
      final c = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email.trim(), password: sandi);
      await c.user!.updateDisplayName(nama.trim());
      await _buatDataAkun(c.user!, nama: nama);
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal mendaftar: $e';
    }
  }

  Future<String?> lupaSandi(String email) async {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())) {
      return 'Format email belum benar.';
    }
    try {
      await FirebaseAuth.instance.setLanguageCode('id');
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return null;
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal mengirim email: $e';
    }
  }

  Future<String?> masukGoogle() async {
    try {
      final penyedia = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(penyedia);
      } else {
        await FirebaseAuth.instance.signInWithProvider(penyedia);
      }
      return null; // data akun dibuat otomatis oleh mulai()
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request' ||
          e.code == 'web-context-canceled') {
        return null;
      }
      if (e.code == 'unauthorized-domain') return 'Alamat web ini belum diizinkan di Firebase.';
      if (e.code == 'popup-blocked') return 'Jendela Google diblokir browser. Izinkan pop-up lalu coba lagi.';
      if (e.code == 'account-exists-with-different-credential') {
        return 'Email ini sudah terdaftar dengan kata sandi. Masuk pakai email & sandi.';
      }
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal masuk dengan Google: $e';
    }
  }

  Future<void> keluar() => FirebaseAuth.instance.signOut();

  Future<void> ubahProfil({required String nama, required String wa, required String alamat}) async {
    final u = user;
    if (u == null) return;
    await _akun.doc(u.uid).update({'nama': nama.trim(), 'wa': wa.trim(), 'alamat': alamat.trim()});
  }

  /// Tambah / hapus menu favorit.
  Future<void> gantiFavorit(String menuId) async {
    final a = akun;
    if (a == null) return;
    await _akun.doc(a.uid).update({
      'favorit': a.favorit.contains(menuId)
          ? FieldValue.arrayRemove([menuId])
          : FieldValue.arrayUnion([menuId]),
    });
  }

  // ----------------------- khusus admin -----------------------

  Stream<List<Akun>> semuaAkun() => _akun.snapshots().map(
      (s) => s.docs.map(Akun.dariDoc).toList()..sort((a, b) => a.nama.compareTo(b.nama)));

  Future<void> ubahPeran(Akun a, String peran) => _akun.doc(a.uid).update({'peran': peran});

  static String _pesanError(String kode) => switch (kode) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' => 'Email atau kata sandi salah.',
        'invalid-email' => 'Format email belum benar.',
        'email-already-in-use' => 'Email ini sudah terdaftar. Silakan masuk.',
        'weak-password' => 'Kata sandi terlalu lemah (minimal 6 karakter).',
        'network-request-failed' => 'Tidak ada koneksi internet.',
        'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
        'operation-not-allowed' => 'Cara masuk ini belum diaktifkan di Firebase.',
        _ => 'Terjadi kesalahan ($kode).',
      };
}
