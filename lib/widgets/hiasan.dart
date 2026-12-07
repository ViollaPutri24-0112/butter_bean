import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// =====================================================================
//  HIASAN: biji kopi melayang, logo, lengkungan, gradasi cokelat
// =====================================================================

/// Gradasi cokelat kopi untuk kepala halaman & banner.
BoxDecoration gradasiKopi({double radius = 28}) => BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: Tema.instance.gelap
            ? const [Color(0xFF5A3A28), Color(0xFF2E1D15)]
            : const [Color(0xFF8A5A40), Color(0xFF5B3A29), Color(0xFF3B2418)],
      ),
    );

/// Lengkungan bawah (atau atas kalau [terbalik]).
class OmbakClipper extends CustomClipper<Path> {
  final double tinggi;
  final bool terbalik;
  const OmbakClipper({this.tinggi = 40, this.terbalik = false});

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    if (terbalik) {
      return Path()
        ..moveTo(0, tinggi)
        ..quadraticBezierTo(w * 0.25, 0, w * 0.5, tinggi * 0.6)
        ..quadraticBezierTo(w * 0.78, tinggi * 1.3, w, tinggi * 0.3)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
    }
    return Path()
      ..lineTo(0, h - tinggi * 0.4)
      ..quadraticBezierTo(w * 0.22, h, w * 0.5, h - tinggi * 0.5)
      ..quadraticBezierTo(w * 0.8, h - tinggi * 1.2, w, h - tinggi * 0.6)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant OmbakClipper old) => old.tinggi != tinggi || old.terbalik != terbalik;
}

/// Menggambar satu biji kopi di titik (0,0) dengan ukuran [r].
void lukisBiji(Canvas c, double r, Color warna, {Color? garis}) {
  final rect = Rect.fromCenter(center: Offset.zero, width: r * 1.4, height: r * 2);
  c.drawOval(rect, Paint()..color = warna);
  final p = Path()
    ..moveTo(0, -r * 0.9)
    ..cubicTo(-r * 0.35, -r * 0.3, r * 0.35, r * 0.3, 0, r * 0.9);
  c.drawPath(
      p,
      Paint()
        ..color = garis ?? Colors.black.withAlpha(70)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.16
        ..strokeCap = StrokeCap.round);
}

/// Biji kopi yang melayang pelan di latar.
class LatarBiji extends StatefulWidget {
  final int jumlah;
  final Color warna;
  const LatarBiji({super.key, this.jumlah = 14, this.warna = const Color(0x22FFFFFF)});

  @override
  State<LatarBiji> createState() => _LatarBijiState();
}

class _LatarBijiState extends State<LatarBiji> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(painter: _BijiPainter(_c, widget.jumlah, widget.warna), size: Size.infinite),
        ),
      );
}

class _BijiPainter extends CustomPainter {
  final Animation<double> a;
  final int jumlah;
  final Color warna;
  _BijiPainter(this.a, this.jumlah, this.warna) : super(repaint: a);

  @override
  void paint(Canvas c, Size s) {
    final acak = math.Random(11);
    for (var i = 0; i < jumlah; i++) {
      final x0 = acak.nextDouble();
      final kec = 0.4 + acak.nextDouble() * 0.6;
      final r = 5 + acak.nextDouble() * 9;
      final fase = (a.value * kec + acak.nextDouble()) % 1;
      final y = s.height * (1.1 - fase * 1.25);
      final x = s.width * x0 + math.sin((fase + i) * math.pi * 2) * 12;
      c.save();
      c.translate(x, y);
      c.rotate(fase * math.pi * 2 * (i.isEven ? 1 : -1));
      lukisBiji(c, r, warna, garis: warna.withAlpha((warna.a * 255 * 0.6).round()));
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_BijiPainter old) => false;
}

/// Logo Butter & Bean: biji kopi di lingkaran + tulisan serif.
class LogoKafe extends StatelessWidget {
  final double ukuran;
  final Color? warna;
  final bool denganTeks;
  const LogoKafe({super.key, this.ukuran = 28, this.warna, this.denganTeks = true});

  @override
  Widget build(BuildContext context) {
    final w = warna ?? Warna.kopi;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TandaKafe(ukuran: ukuran, warna: w),
        if (denganTeks) ...[
          SizedBox(width: ukuran * 0.3),
          Text('Butter & Bean', style: Huruf.serif(ukuran * 0.78, warna: w)),
        ],
      ],
    );
  }
}

/// Tanda logo saja (lingkaran + biji kopi + kilau mentega).
class TandaKafe extends StatelessWidget {
  final double ukuran;
  final Color warna;
  const TandaKafe({super.key, this.ukuran = 28, required this.warna});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(ukuran), painter: _TandaPainter(warna));
}

class _TandaPainter extends CustomPainter {
  final Color warna;
  _TandaPainter(this.warna);

  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2;
    c.drawCircle(Offset(r, r), r * 0.94,
        Paint()..color = warna..style = PaintingStyle.stroke..strokeWidth = r * 0.1);
    c.save();
    c.translate(r, r * 1.04);
    c.rotate(0.45);
    lukisBiji(c, r * 0.5, warna, garis: warna == Colors.white ? const Color(0xFF5B3A29) : Colors.white);
    c.restore();
    // Kilau mentega kecil di kanan atas
    c.drawCircle(Offset(r * 1.45, r * 0.55), r * 0.14, Paint()..color = const Color(0xFFF2C98A));
  }

  @override
  bool shouldRepaint(_TandaPainter old) => old.warna != warna;
}
