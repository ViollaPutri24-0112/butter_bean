import 'package:flutter/material.dart';

import '../models/menu.dart';
import '../theme/app_theme.dart';
import '../data/foto_bawaan.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/motor_antar.dart';

// =====================================================================
//  LAYAR PEMBUKA
//  Latar putih bersih, peta jalan dilihat dari atas.
//  Motor kurir berangkat dari kafe Butter & Bean (kanopi bergaris),
//  mengantar sampai rumah pembeli, lalu peta meredup, cangkir kopi
//  asli muncul, dan nama "Butter & Bean" naik dari bawah.
// =====================================================================

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3700))..forward();
  late final AnimationController _uap =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _c.dispose();
    _uap.dispose();
    super.dispose();
  }

  Animation<double> _jeda(double a, double b, [Curve kurva = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: kurva));

  @override
  Widget build(BuildContext context) {
    final jalan = _jeda(0.0, 0.56, Curves.easeInOutCubic);
    final peta = _jeda(0.0, 0.2);
    final redup = _jeda(0.6, 0.76);
    final cangkir = _jeda(0.6, 0.82, Curves.easeOutBack);
    final nama = _jeda(0.7, 0.9);
    final sub = _jeda(0.8, 1.0);
    final gelap = Tema.instance.gelap;

    return Scaffold(
      backgroundColor: gelap ? Warna.krem : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ---------- Peta + motor, lalu cangkir kopi muncul ----------
            Expanded(
              flex: 7,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (context, child) => Opacity(
                        opacity: peta.value * (1 - 0.75 * redup.value),
                        child: child,
                      ),
                      child: ShaderMask(
                        // Tepi peta memudar ke putih supaya menyatu dengan latar
                        shaderCallback: (r) => const RadialGradient(
                          radius: 0.95,
                          colors: [Colors.white, Colors.white, Color(0x00FFFFFF)],
                          stops: [0, 0.72, 1],
                        ).createShader(r),
                        blendMode: BlendMode.dstIn,
                        child: AnimatedBuilder(
                          animation: jalan,
                          builder: (context, _) => CustomPaint(
                            painter: PetaMotor(jalan.value, gelap: gelap),
                            size: Size.infinite,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Cangkir beruap dalam lingkaran peach
                  ScaleTransition(
                    scale: cangkir,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Warna.kopiMuda,
                        border: Border.all(color: Warna.kartu, width: 6),
                        boxShadow: bayangLembut,
                      ),
                      child: ClipOval(
                        child: FotoMenu(
                          fotoPembuka,
                          cadangan: Padding(
                            padding: const EdgeInsets.all(14),
                            child: CustomPaint(painter: LukisMenu(Gambar.kopiPanas, 0, uap: _uap)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Nama + kalimat ----------
            FadeTransition(
              opacity: nama,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.5), end: Offset.zero).animate(nama),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'Butter ', style: Huruf.serif(42, warna: Warna.judul)),
                    TextSpan(text: '& Bean', style: Huruf.serif(42, warna: Warna.karamel)),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 10),
            FadeTransition(
              opacity: sub,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Roti hangat & kopi enak,\ndiantar sampai depan pintumu.',
                  textAlign: TextAlign.center,
                  style: Huruf.isi(14.5, warna: Warna.abu, tinggi: 1.5),
                ),
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
