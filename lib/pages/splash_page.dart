import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/menu.dart';
import '../theme/app_theme.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi_menu.dart';

// =====================================================================
//  LAYAR PEMBUKA
//  Cangkir kopi beruap muncul memantul, croissant menyusul,
//  lalu tulisan "Butter & Bean" muncul huruf demi huruf.
// =====================================================================

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _masuk =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();
  late final AnimationController _uap =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _masuk.dispose();
    _uap.dispose();
    super.dispose();
  }

  Animation<double> _jeda(double a, double b, [Curve c = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _masuk, curve: Interval(a, b, curve: c));

  @override
  Widget build(BuildContext context) {
    const nama = 'Butter & Bean';
    final cangkir = _jeda(0.0, 0.45, Curves.elasticOut);
    final roti = _jeda(0.25, 0.6, Curves.easeOutBack);
    final garis = _jeda(0.7, 0.9);
    final sub = _jeda(0.8, 1.0);

    return Scaffold(
      body: Container(
        decoration: gradasiKopi(radius: 0),
        child: Stack(
          children: [
            const Positioned.fill(child: LatarBiji(jumlah: 18)),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ---------- Cangkir + croissant ----------
                  SizedBox(
                    width: 230,
                    height: 180,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 30,
                          top: 0,
                          child: ScaleTransition(
                            scale: cangkir,
                            child: SizedBox(
                              width: 170,
                              height: 170,
                              child: CustomPaint(painter: LukisMenu(Gambar.kopiPanas, 0, uap: _uap)),
                            ),
                          ),
                        ),
                        Positioned(
                          right: -6,
                          bottom: 0,
                          child: FadeTransition(
                            opacity: roti,
                            child: SlideTransition(
                              position: Tween(begin: const Offset(0.6, 0), end: Offset.zero).animate(roti),
                              child: Transform.rotate(
                                angle: -0.18,
                                child: const SizedBox(
                                  width: 90,
                                  height: 90,
                                  child: CustomPaint(painter: _CroissantSaja()),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // ---------- Nama muncul huruf demi huruf ----------
                  AnimatedBuilder(
                    animation: _masuk,
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < nama.length; i++)
                          Builder(builder: (context) {
                            final mulai = 0.35 + i * 0.025;
                            final t = ((_masuk.value - mulai) / 0.2).clamp(0.0, 1.0);
                            return Opacity(
                              opacity: t,
                              child: Transform.translate(
                                offset: Offset(0, 14 * (1 - Curves.easeOut.transform(t))),
                                child: Text(nama[i], style: Huruf.serif(40, warna: Colors.white)),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizeTransition(
                    sizeFactor: garis,
                    axis: Axis.horizontal,
                    child: Container(
                      width: 110,
                      height: 2,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0x00F2C98A), Color(0xFFF2C98A), Color(0x00F2C98A)],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeTransition(
                    opacity: sub,
                    child: Text('BAKERY  ·  CAKE  ·  COFFEE',
                        style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: const Color(0xFFF2DCC4))
                            .copyWith(letterSpacing: 3)),
                  ),
                  const SizedBox(height: 34),
                  FadeTransition(opacity: sub, child: _Titik(animasi: _uap)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Croissant tanpa piring untuk layar pembuka.
class _CroissantSaja extends CustomPainter {
  const _CroissantSaja();

  @override
  void paint(Canvas c, Size s) {
    LukisMenu(Gambar.croissant, 0, piring: false).paint(c, s);
  }

  @override
  bool shouldRepaint(_CroissantSaja old) => false;
}

class _Titik extends StatelessWidget {
  final Animation<double> animasi;
  const _Titik({required this.animasi});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: animasi,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(
                      (110 + 145 * (0.5 + 0.5 * math.sin((animasi.value * 3 - i * 0.35) * math.pi * 2))).round()),
                ),
              ),
          ],
        ),
      );
}
