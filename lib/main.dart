import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'admin/admin_shell.dart';
import 'firebase_options.dart';
import 'pages/login_page.dart';
import 'pages/perkenalan_page.dart';
import 'kurir/kurir_shell.dart';
import 'pages/splash_page.dart';
import 'pembeli/pembeli_shell.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/bingkai_hp.dart';
import 'widgets/ui_dasar.dart' show kunciPesan;

// =====================================================================
//  BUTTER & BEAN
//  Aplikasi kafe roti, kue, dan kopi.
//
//    Belum masuk  -> Perkenalan, lalu Masuk / Daftar
//    Pembeli      -> pembeli/  (menu, keranjang, lacak pesanan, poin)
//    Admin        -> admin/    (pesanan masuk, menu, rekap, pengaturan)
//
//  Data di Firebase (Auth + Firestore, koleksi berawalan bb_).
// =====================================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Tema.instance.muat();
  await StatusPerkenalan.instance.muat();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AuthService.instance.mulai();
  runApp(const ButterBeanApp());
}

class ButterBeanApp extends StatelessWidget {
  const ButterBeanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Tema.instance,
      builder: (context, _) => MaterialApp(
        title: 'Butter & Bean',
        debugShowCheckedModeBanner: false,
        theme: temaKafe(),
        scaffoldMessengerKey: kunciPesan,
        builder: (context, child) => BingkaiHp(child: child ?? const SizedBox()),
        home: KeyedSubtree(key: ValueKey(Tema.instance.gelap), child: const Gerbang()),
      ),
    );
  }
}

bool _pembukaSelesai = false;

/// false = setelah layar pembuka langsung ke halaman Masuk (seperti contoh video).
/// Ubah ke true kalau ingin halaman perkenalan geser-geser muncul lagi.
const tampilkanPerkenalan = false;

/// Memilih halaman sesuai status login & peran akun.
class Gerbang extends StatefulWidget {
  const Gerbang({super.key});

  @override
  State<Gerbang> createState() => _GerbangState();
}

class _GerbangState extends State<Gerbang> {
  @override
  void initState() {
    super.initState();
    if (!_pembukaSelesai) {
      Future.delayed(const Duration(milliseconds: 4000), () {
        _pembukaSelesai = true;
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([AuthService.instance, StatusPerkenalan.instance]),
      builder: (context, _) {
        final a = AuthService.instance;
        final Widget halaman;
        if (!_pembukaSelesai || (a.user != null && a.memuat)) {
          halaman = const SplashPage(key: ValueKey('pembuka'));
        } else if (tampilkanPerkenalan && a.user == null && !StatusPerkenalan.instance.sudah) {
          halaman = const PerkenalanPage(key: ValueKey('perkenalan'));
        } else if (a.user == null || a.akun == null) {
          halaman = const LoginPage(key: ValueKey('masuk'));
        } else if (a.akun!.nonaktif) {
          halaman = const NonaktifPage(key: ValueKey('nonaktif'));
        } else if (a.akun!.kurir) {
          halaman = const KurirShell(key: ValueKey('kurir'));
        } else if (a.akun!.admin) {
          halaman = const AdminShell(key: ValueKey('admin'));
        } else {
          halaman = const PembeliShell(key: ValueKey('pembeli'));
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(scale: Tween(begin: 1.04, end: 1.0).animate(anim), child: child),
          ),
          child: halaman,
        );
      },
    );
  }
}
