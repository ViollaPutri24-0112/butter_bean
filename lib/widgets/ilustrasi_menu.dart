import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/foto_bawaan.dart';
import '../models/menu.dart';
import '../theme/app_theme.dart';

// =====================================================================
//  ILUSTRASI MENU
//  Menu memakai FOTO ASLI (lihat data/foto_bawaan.dart). Ilustrasi yang
//  digambar dengan kode dipakai sebagai cadangan selagi foto dimuat
//  atau kalau tidak ada internet.
// =====================================================================

/// Gambar menu: FOTO ASLI kalau ada, kalau tidak ada / gagal dimuat
/// tampil ilustrasi di atas latar krem membulat.
class GambarMenu extends StatelessWidget {
  final String gambar;
  final String foto;
  final double ukuran;
  final double radius;

  /// Uap panas bergerak (untuk minuman panas).
  final bool hidup;

  const GambarMenu(this.gambar,
      {super.key, this.foto = '', this.ukuran = 80, this.radius = 20, this.hidup = false});

  @override
  Widget build(BuildContext context) {
    final ilustrasi = _ilustrasi();
    if (foto.trim().isEmpty) return ilustrasi;
    return SizedBox(
      width: ukuran,
      height: ukuran,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: FotoMenu(foto, cadangan: ilustrasi),
      ),
    );
  }

  Widget _ilustrasi() {
    final latar = Tema.instance.gelap
        ? const [Color(0xFF3A2A21), Color(0xFF2A1E17)]
        : const [Color(0xFFF8ECDF), Color(0xFFEFDCC8)];
    final isi = RepaintBoundary(
      child: hidup && _adaUap(gambar)
          ? _UapHidup(gambar: gambar)
          : CustomPaint(painter: LukisMenu(gambar, 0.0)),
    );
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: latar),
      ),
      child: isi,
    );
  }
}

/// Foto menu dari internet (https://...) atau dari folder assets/menu/.
class FotoMenu extends StatelessWidget {
  final String foto;
  final Widget cadangan;
  final BoxFit fit;
  const FotoMenu(this.foto, {super.key, required this.cadangan, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final f = foto.trim();
    Widget gagal(BuildContext c, Object e, StackTrace? s) => cadangan;
    if (f.startsWith('http')) {
      return Image.network(
        f,
        fit: fit,
        errorBuilder: gagal,
        loadingBuilder: (c, child, progres) => progres == null ? child : cadangan,
      );
    }
    // File sendiri di assets/menu/ dulu; kalau tidak ada, foto bawaan dari internet.
    final bawaan = fotoBawaan[f];
    return Image.asset(
      'assets/menu/$f',
      fit: fit,
      errorBuilder: bawaan == null ? gagal : (c, e, s) => FotoMenu(bawaan, cadangan: cadangan, fit: fit),
    );
  }
}

bool _adaUap(String g) => const [
      Gambar.kopiPanas, Gambar.kopiSusu, Gambar.espresso, Gambar.matcha, Gambar.cokelat,
    ].contains(g);

class _UapHidup extends StatefulWidget {
  final String gambar;
  const _UapHidup({required this.gambar});

  @override
  State<_UapHidup> createState() => _UapHidupState();
}

class _UapHidupState extends State<_UapHidup> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: LukisMenu(widget.gambar, 0, uap: _c));
}

/// Pelukis semua jenis menu. [t] tidak dipakai lagi (dibiarkan untuk kemudahan).
class LukisMenu extends CustomPainter {
  final String gambar;
  final Animation<double>? uap;

  /// false = roti/kue digambar tanpa piring.
  final bool piring;
  LukisMenu(this.gambar, double t, {this.uap, this.piring = true}) : super(repaint: uap);

  // ---------- Warna bahan ----------
  static const _kopiTua = Color(0xFF4A2A1A);
  static const _kopi = Color(0xFF7B4A2E);
  static const _krema = Color(0xFFC08A5B);
  static const _susu = Color(0xFFF6EBDD);
  static const _putih = Color(0xFFFFFFFF);
  static const _cangkir = Color(0xFFFDFBF8);
  static const _bayang = Color(0x22000000);
  static const _emas = Color(0xFFE0A458);
  static const _emasTua = Color(0xFFB86E2E);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    c.save();
    // Semua gambar dilukis di kotak 100x100 lalu diperbesar.
    c.scale(w / 100, s.height / 100);
    switch (gambar) {
      case Gambar.kopiPanas:
        _cangkirPanas(c, _kopi, _krema, hati: true);
      case Gambar.matcha:
        _cangkirPanas(c, const Color(0xFF7FA650), const Color(0xFFB9D38F), daun: true);
      case Gambar.cokelat:
        _cangkirPanas(c, const Color(0xFF5A3322), const Color(0xFF8A5A40), marshmallow: true);
      case Gambar.espresso:
        _espresso(c);
      case Gambar.kopiSusu:
        _mocha(c);
      case Gambar.esKopi:
        _gelasEs(c, atas: const Color(0xFFEAD6BF), bawah: const Color(0xFF8B5A3A));
      case Gambar.teh:
        _gelasEs(c, atas: const Color(0xFFE9A84C), bawah: const Color(0xFFC77A23), lemon: true);
      case Gambar.croissant:
        if (piring) _piring(c);
        _croissant(c);
      case Gambar.roti:
        if (piring) _piring(c);
        _rotiSobek(c);
      case Gambar.rotiManis:
        if (piring) _piring(c);
        _cinnamonRoll(c);
      case Gambar.kue:
        if (piring) _piring(c);
        _potongKue(c, lapisan: const Color(0xFFB3383F), atas: const Color(0xFFFFF3EA), stroberi: true);
      case Gambar.cheesecake:
        if (piring) _piring(c);
        _potongKue(c, lapisan: const Color(0xFFF6DDAA), atas: const Color(0xFF6B3A1E), gosong: true);
      case Gambar.donat:
        if (piring) _piring(c);
        _donat(c);
      case Gambar.kukis:
        if (piring) _piring(c);
        _kukis(c, 50, 58, 20);
        _kukis(c, 36, 50, 13);
      default:
        _cangkirPanas(c, _kopi, _krema, hati: true);
    }
    c.restore();
  }

  Paint _cat(Color w) => Paint()..color = w..isAntiAlias = true;

  // ------------------------------------------------------------------
  //  Minuman panas dalam cangkir (dilihat agak dari atas)
  // ------------------------------------------------------------------
  void _cangkirPanas(Canvas c, Color isi, Color pinggir,
      {bool hati = false, bool daun = false, bool marshmallow = false}) {
    // Tatakan
    c.drawOval(const Rect.fromLTWH(12, 66, 76, 20), _cat(_bayang));
    c.drawOval(const Rect.fromLTWH(12, 62, 76, 20), _cat(_cangkir));
    c.drawOval(const Rect.fromLTWH(24, 66, 52, 12), _cat(const Color(0xFFEDE3D8)));
    // Badan cangkir
    final badan = Path()
      ..moveTo(22, 40)
      ..quadraticBezierTo(24, 70, 50, 72)
      ..quadraticBezierTo(76, 70, 78, 40)
      ..close();
    c.drawPath(badan, _cat(_cangkir));
    c.drawPath(
        badan,
        Paint()
          ..shader = const LinearGradient(colors: [Color(0x00000000), Color(0x18000000)])
              .createShader(const Rect.fromLTWH(22, 40, 56, 32)));
    // Gagang
    c.drawArc(
        const Rect.fromLTWH(70, 44, 18, 16),
        -math.pi / 2,
        math.pi,
        false,
        Paint()
          ..color = _cangkir
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5);
    // Bibir cangkir & isi
    c.drawOval(const Rect.fromLTWH(21, 33, 58, 15), _cat(_cangkir));
    c.drawOval(const Rect.fromLTWH(24, 35, 52, 11), _cat(pinggir));
    c.drawOval(const Rect.fromLTWH(27, 36.5, 46, 8), _cat(isi));
    if (hati) _hati(c, 50, 40.5, 8, _susu);
    if (daun) {
      final d = Path()
        ..moveTo(42, 41)
        ..quadraticBezierTo(50, 34, 58, 41)
        ..quadraticBezierTo(50, 46, 42, 41);
      c.drawPath(d, _cat(const Color(0xFFF1F5E6)));
    }
    if (marshmallow) {
      for (final o in const [Offset(42, 39), Offset(50, 41), Offset(57, 38.5)]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 7, height: 5), const Radius.circular(2)),
            _cat(const Color(0xFFFFF1F4)));
      }
    }
    _uap(c, 50, 30);
  }

  void _hati(Canvas c, double x, double y, double r, Color w) {
    final p = Path()
      ..moveTo(x, y + r * 0.55)
      ..cubicTo(x - r * 1.2, y - r * 0.1, x - r * 0.45, y - r * 0.9, x, y - r * 0.25)
      ..cubicTo(x + r * 0.45, y - r * 0.9, x + r * 1.2, y - r * 0.1, x, y + r * 0.55);
    c.drawPath(p, _cat(w));
  }

  /// Uap panas berupa garis bergelombang (bergerak kalau [uap] ada).
  void _uap(Canvas c, double x, double y) {
    final t = uap?.value ?? 0.3;
    final cat = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final fase = (t + i / 3) % 1;
      final alpha = (math.sin(fase * math.pi) * 150).round();
      cat.color = Color.fromARGB(alpha, 255, 255, 255);
      final dx = x - 9 + i * 9.0;
      final naik = fase * 8;
      final p = Path()..moveTo(dx, y - naik);
      for (var k = 1; k <= 3; k++) {
        p.quadraticBezierTo(dx + (k.isOdd ? 4 : -4), y - naik - k * 4 + 2, dx, y - naik - k * 4);
      }
      c.drawPath(p, cat);
    }
  }

  void _espresso(Canvas c) {
    c.drawOval(const Rect.fromLTWH(22, 68, 56, 14), _cat(_bayang));
    c.drawOval(const Rect.fromLTWH(22, 64, 56, 14), _cat(_cangkir));
    final badan = Path()
      ..moveTo(32, 46)
      ..quadraticBezierTo(33, 70, 50, 71)
      ..quadraticBezierTo(67, 70, 68, 46)
      ..close();
    c.drawPath(badan, _cat(_cangkir));
    c.drawArc(const Rect.fromLTWH(63, 50, 13, 11), -math.pi / 2, math.pi, false,
        Paint()..color = _cangkir..style = PaintingStyle.stroke..strokeWidth = 4);
    c.drawOval(const Rect.fromLTWH(31, 41, 38, 10), _cat(_cangkir));
    c.drawOval(const Rect.fromLTWH(33, 42.5, 34, 7), _cat(_krema));
    c.drawOval(const Rect.fromLTWH(37, 43.5, 26, 5), _cat(_kopiTua));
    _uap(c, 50, 38);
  }

  void _mocha(Canvas c) {
    c.drawOval(const Rect.fromLTWH(24, 78, 52, 10), _cat(_bayang));
    // Gelas tinggi
    final gelas = Path()
      ..moveTo(30, 36)
      ..lineTo(34, 82)
      ..quadraticBezierTo(50, 86, 66, 82)
      ..lineTo(70, 36)
      ..close();
    c.drawPath(gelas, _cat(const Color(0xFFF3E4D6)));
    // Lapisan kopi, cokelat, susu
    c.save();
    c.clipPath(gelas);
    c.drawRect(const Rect.fromLTWH(20, 62, 60, 30), _cat(_kopiTua));
    c.drawRect(const Rect.fromLTWH(20, 48, 60, 14), _cat(_kopi));
    c.drawRect(const Rect.fromLTWH(20, 36, 60, 12), _cat(const Color(0xFFD9B898)));
    c.drawRect(const Rect.fromLTWH(30, 36, 6, 50), _cat(const Color(0x33FFFFFF)));
    c.restore();
    // Whipped cream berputar
    for (final (o, r) in const [
      (Offset(50, 24), 8.0),
      (Offset(41, 31), 9.0),
      (Offset(59, 31), 9.0),
      (Offset(50, 33), 10.0),
    ]) {
      c.drawCircle(o, r, _cat(_putih));
    }
    // Siraman cokelat
    final siram = Paint()
      ..color = const Color(0xFF6B3A22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final p = Path()
      ..moveTo(38, 30)
      ..quadraticBezierTo(46, 22, 52, 28)
      ..quadraticBezierTo(58, 34, 63, 27);
    c.drawPath(p, siram);
    c.drawCircle(const Offset(50, 17), 2.6, _cat(const Color(0xFF6B3A22)));
  }

  void _gelasEs(Canvas c, {required Color atas, required Color bawah, bool lemon = false}) {
    c.drawOval(const Rect.fromLTWH(26, 80, 48, 9), _cat(_bayang));
    final gelas = Path()
      ..moveTo(28, 26)
      ..lineTo(33, 82)
      ..quadraticBezierTo(50, 86, 67, 82)
      ..lineTo(72, 26)
      ..close();
    c.save();
    c.clipPath(gelas);
    c.drawRect(
        const Rect.fromLTWH(20, 34, 60, 60),
        Paint()
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [atas, bawah])
              .createShader(const Rect.fromLTWH(20, 34, 60, 56)));
    // Es batu
    for (final (o, a) in const [(Offset(42, 42), 0.3), (Offset(58, 47), -0.2), (Offset(47, 58), 0.1)]) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(a);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -6, 12, 12), const Radius.circular(3)),
          _cat(const Color(0x88FFFFFF)));
      c.restore();
    }
    c.drawRect(const Rect.fromLTWH(31, 26, 5, 60), _cat(const Color(0x40FFFFFF)));
    c.restore();
    // Tepi gelas
    c.drawPath(
        gelas,
        Paint()
          ..color = const Color(0x55FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    // Sedotan
    c.drawLine(const Offset(56, 14), const Offset(52, 60),
        Paint()..color = const Color(0xFF3E2A20)..strokeWidth = 4..strokeCap = StrokeCap.round);
    if (lemon) {
      c.drawCircle(const Offset(70, 30), 9, _cat(const Color(0xFFF7E27A)));
      c.drawCircle(const Offset(70, 30), 6.5, _cat(const Color(0xFFFBF0B0)));
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        c.drawLine(const Offset(70, 30), Offset(70 + math.cos(a) * 6, 30 + math.sin(a) * 6),
            Paint()..color = const Color(0xFFF2D65A)..strokeWidth = 1);
      }
    }
  }

  // ------------------------------------------------------------------
  //  Roti & kue di atas piring
  // ------------------------------------------------------------------
  void _piring(Canvas c) {
    c.drawOval(const Rect.fromLTWH(10, 64, 80, 24), _cat(_bayang));
    c.drawOval(const Rect.fromLTWH(10, 60, 80, 24), _cat(_cangkir));
    c.drawOval(const Rect.fromLTWH(20, 64, 60, 16), _cat(const Color(0xFFF1E7DC)));
  }

  void _croissant(Canvas c) {
    // Lima lapisan membentuk bulan sabit
    const ruas = [
      (Offset(26, 60), 10.0, 8.0, 0.9),
      (Offset(36, 52), 13.0, 11.0, 0.5),
      (Offset(50, 49), 15.0, 13.0, 0.0),
      (Offset(64, 52), 13.0, 11.0, -0.5),
      (Offset(74, 60), 10.0, 8.0, -0.9),
    ];
    for (final (o, rx, ry, a) in ruas) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(a);
      final r = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
      c.drawOval(
          r,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.5),
              colors: [Color(0xFFF2C27A), _emas, _emasTua],
              stops: [0.0, 0.55, 1.0],
            ).createShader(r));
      // Garis lipatan
      c.drawArc(r.deflate(3), math.pi * 1.1, math.pi * 0.8, false,
          Paint()..color = const Color(0x55FFFFFF)..style = PaintingStyle.stroke..strokeWidth = 1.4);
      c.restore();
    }
  }

  void _rotiSobek(Canvas c) {
    for (final o in const [Offset(36, 56), Offset(64, 56), Offset(50, 50)]) {
      final r = Rect.fromCenter(center: o, width: 30, height: 24);
      c.drawOval(
          r,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.2, -0.6),
              colors: [Color(0xFFF5CF8E), Color(0xFFD9913F), Color(0xFFA8622A)],
              stops: [0.0, 0.6, 1.0],
            ).createShader(r));
      c.drawOval(Rect.fromCenter(center: o.translate(-3, -6), width: 10, height: 4), _cat(const Color(0x44FFFFFF)));
    }
  }

  void _cinnamonRoll(Canvas c) {
    const pusat = Offset(50, 54);
    c.drawCircle(pusat, 21, _cat(const Color(0xFFD08A45)));
    c.drawCircle(pusat, 18, _cat(const Color(0xFFE3A764)));
    // Spiral kayu manis
    final p = Path();
    for (var i = 0; i <= 120; i++) {
      final a = i * 0.16;
      final r = 2 + a * 1.05;
      final o = pusat + Offset(math.cos(a) * r, math.sin(a) * r * 0.9);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    c.drawPath(p, Paint()..color = const Color(0xFF8A4A22)..style = PaintingStyle.stroke..strokeWidth = 2.2);
    // Glaze putih
    final glaze = Paint()
      ..color = const Color(0xEEFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(36, 46), const Offset(62, 62), glaze);
    c.drawLine(const Offset(40, 62), const Offset(64, 44), glaze);
  }

  void _potongKue(Canvas c,
      {required Color lapisan, required Color atas, bool stroberi = false, bool gosong = false}) {
    // Potongan kue: sisi depan (persegi) + atas (segitiga)
    const kiri = Offset(26, 46);
    const kanan = Offset(66, 40);
    const ujung = Offset(80, 50);
    const tinggi = 24.0;
    // Sisi samping (lapisan)
    final samping = Path()
      ..moveTo(kiri.dx, kiri.dy)
      ..lineTo(ujung.dx, ujung.dy)
      ..lineTo(ujung.dx, ujung.dy + tinggi)
      ..lineTo(kiri.dx, kiri.dy + tinggi)
      ..close();
    c.drawPath(samping, _cat(lapisan));
    // Garis krim di antara lapisan
    final krim = _cat(gosong ? const Color(0xFFFFF4D6) : const Color(0xFFFFF3EA));
    for (final y in const [8.0, 16.0]) {
      final l = Path()
        ..moveTo(kiri.dx, kiri.dy + y)
        ..lineTo(ujung.dx, ujung.dy + y)
        ..lineTo(ujung.dx, ujung.dy + y + 2.5)
        ..lineTo(kiri.dx, kiri.dy + y + 2.5)
        ..close();
      c.drawPath(l, krim);
    }
    // Sisi belakang (gelap)
    final belakang = Path()
      ..moveTo(kanan.dx, kanan.dy)
      ..lineTo(ujung.dx, ujung.dy)
      ..lineTo(ujung.dx, ujung.dy + tinggi)
      ..lineTo(kanan.dx, kanan.dy + tinggi)
      ..close();
    c.drawPath(belakang, _cat(const Color(0x22000000)));
    // Permukaan atas
    final atasP = Path()
      ..moveTo(kiri.dx, kiri.dy)
      ..lineTo(kanan.dx, kanan.dy)
      ..lineTo(ujung.dx, ujung.dy)
      ..close();
    c.drawPath(atasP, _cat(atas));
    if (gosong) {
      c.drawPath(
          atasP,
          Paint()
            ..shader = const RadialGradient(colors: [Color(0xFF3A1E10), Color(0x003A1E10)])
                .createShader(const Rect.fromLTWH(40, 36, 30, 16)));
    }
    if (stroberi) {
      final s = Path()
        ..moveTo(56, 35)
        ..quadraticBezierTo(48, 36, 52, 46)
        ..quadraticBezierTo(56, 50, 60, 46)
        ..quadraticBezierTo(64, 36, 56, 35);
      c.drawPath(s, _cat(const Color(0xFFE2343F)));
      c.drawCircle(const Offset(55, 40), 0.8, _cat(const Color(0xFFFFE08A)));
      c.drawCircle(const Offset(58, 43), 0.8, _cat(const Color(0xFFFFE08A)));
      c.drawOval(const Rect.fromLTWH(52, 32, 8, 4), _cat(const Color(0xFF4E9A4A)));
    }
  }

  void _donat(Canvas c) {
    const o = Offset(50, 56);
    c.drawOval(Rect.fromCenter(center: o, width: 52, height: 40), _cat(const Color(0xFFD48C45)));
    c.drawOval(Rect.fromCenter(center: o.translate(0, -3), width: 48, height: 34), _cat(const Color(0xFF7A3E26)));
    c.drawOval(Rect.fromCenter(center: o.translate(0, -2), width: 16, height: 10), _cat(const Color(0xFFF1E7DC)));
    // Taburan warna-warni
    const warna = [Color(0xFFFFD166), Color(0xFFEF476F), Color(0xFF06D6A0), Color(0xFFFFFFFF), Color(0xFF8ECAE6)];
    final acak = math.Random(3);
    for (var i = 0; i < 22; i++) {
      final a = acak.nextDouble() * math.pi * 2;
      final r = 11 + acak.nextDouble() * 10;
      final p = o.translate(math.cos(a) * r, math.sin(a) * r * 0.7 - 3);
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(acak.nextDouble() * math.pi);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-2, -0.7, 4, 1.4), const Radius.circular(1)),
          _cat(warna[i % warna.length]));
      c.restore();
    }
  }

  void _kukis(Canvas c, double x, double y, double r) {
    c.drawCircle(Offset(x, y), r, _cat(const Color(0xFFD9A15C)));
    c.drawCircle(Offset(x - r * 0.15, y - r * 0.15), r * 0.82, _cat(const Color(0xFFE6B574)));
    final acak = math.Random(x.toInt());
    for (var i = 0; i < 7; i++) {
      final a = acak.nextDouble() * math.pi * 2;
      final d = acak.nextDouble() * r * 0.7;
      c.drawCircle(Offset(x + math.cos(a) * d, y + math.sin(a) * d), r * 0.11, _cat(const Color(0xFF4A2A1A)));
    }
  }

  @override
  bool shouldRepaint(LukisMenu old) => old.gambar != gambar;
}
