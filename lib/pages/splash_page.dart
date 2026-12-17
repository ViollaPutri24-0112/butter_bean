import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/foto_bawaan.dart';
import '../models/menu.dart';
import '../theme/app_theme.dart';
import '../widgets/ilustrasi_menu.dart';

// =====================================================================
//  LAYAR PEMBUKA
//  Latar putih bersih. Foto kopi asli muncul membal di tengah,
//  lingkaran peach berdenyut di belakangnya, lalu nama
//  "Butter & Bean", kalimat pendek, dan titik-titik memuat.
//  Semuanya selalu di tengah layar, di HP maupun laptop.
// =====================================================================

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..forward();
  late final AnimationController _ulang =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    _ulang.dispose();
    super.dispose();
  }

  Animation<double> _jeda(double a, double b, [Curve kurva = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: kurva));

  @override
  Widget build(BuildContext context) {
    final lingkaran = _jeda(0.0, 0.35);
    final foto = _jeda(0.08, 0.5, Curves.easeOutBack);
    final nama = _jeda(0.4, 0.7);
    final sub = _jeda(0.55, 0.85);
    final titik = _jeda(0.75, 1.0);
    final gelap = Tema.instance.gelap;

    return Scaffold(
      backgroundColor: gelap ? Warna.krem : Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ---------- Foto kopi + lingkaran peach berdenyut ----------
              SizedBox(
                width: 260,
                height: 260,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_c, _ulang]),
                  builder: (context, child) {
                    final denyut = 1 + 0.04 * math.sin(_ulang.value * 2 * math.pi);
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: lingkaran.value * denyut,
                          child: Container(
                            width: 250,
                            height: 250,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: Warna.kopiMuda),
                          ),
                        ),
                        Transform.scale(scale: foto.value, child: child),
                      ],
                    );
                  },
                  child: Container(
                    width: 196,
                    height: 196,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 6),
                      boxShadow: const [
                        BoxShadow(color: Color(0x33D65F1C), blurRadius: 30, offset: Offset(0, 12)),
                      ],
                    ),
                    child: ClipOval(
                      child: FotoMenu(
                        fotoPembuka,
                        cadangan: Container(
                          color: Warna.kopiMuda,
                          padding: const EdgeInsets.all(18),
                          child: CustomPaint(painter: LukisMenu(Gambar.kopiPanas, 0, uap: _ulang)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 26),

              // ---------- Nama ----------
              FadeTransition(
                opacity: nama,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(nama),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: 'Butter ', style: Huruf.serif(42, warna: Warna.judul)),
                      TextSpan(text: '& Bean', style: Huruf.serif(42, warna: Warna.karamel)),
                    ]),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // ---------- Kalimat ----------
              FadeTransition(
                opacity: sub,
                child: Text(
                  'Roti hangat & kopi enak,\ndiantar sampai depan pintumu.',
                  textAlign: TextAlign.center,
                  style: Huruf.isi(14.5, warna: Warna.abu, tinggi: 1.5),
                ),
              ),
              const SizedBox(height: 30),

              // ---------- Titik-titik memuat ----------
              FadeTransition(
                opacity: titik,
                child: AnimatedBuilder(
                  animation: _ulang,
                  builder: (context, _) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Warna.karamel.withAlpha(
                              (90 + 165 * (0.5 + 0.5 * math.sin((_ulang.value - i * 0.18) * 2 * math.pi)))
                                  .round(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
