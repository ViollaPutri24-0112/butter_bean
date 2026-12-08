import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// =====================================================================
//  MOTOR KURIR BUTTER & BEAN (dilihat dari atas)
//  Dipakai di layar pembuka (motor berjalan di peta)
//  dan di layar "Sedang masuk..." (motor ngebut).
// =====================================================================

/// Menggambar motor di titik (0,0), menghadap ke ATAS. [s] = ukuran dasar.
void lukisMotor(Canvas c, double s) {
  final cat = Paint()..isAntiAlias = true;

  // Bayangan
  c.drawOval(
    Rect.fromCenter(center: Offset(s * 0.18, s * 0.25), width: s * 1.25, height: s * 2.6),
    cat..color = const Color(0x22000000),
  );

  // Roda depan & belakang
  cat.color = const Color(0xFF3B2418);
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(0, -s * 1.12), width: s * 0.32, height: s * 0.45), Radius.circular(s * 0.12)),
      cat);
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(0, s * 1.15), width: s * 0.34, height: s * 0.45), Radius.circular(s * 0.12)),
      cat);

  // Badan motor (oranye)
  cat.color = const Color(0xFFF28C38);
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: s * 0.92, height: s * 2.15), Radius.circular(s * 0.46)),
      cat);

  // Setang
  final garis = Paint()
    ..color = const Color(0xFF3B2418)
    ..strokeWidth = s * 0.14
    ..strokeCap = StrokeCap.round;
  c.drawLine(Offset(-s * 0.72, -s * 0.62), Offset(s * 0.72, -s * 0.62), garis);

  // Kotak antar di belakang (putih, ada gambar cangkir)
  cat.color = Colors.white;
  final kotak = Rect.fromCenter(center: Offset(0, s * 0.78), width: s * 1.12, height: s * 0.86);
  c.drawRRect(RRect.fromRectAndRadius(kotak, Radius.circular(s * 0.16)), cat);
  cat.color = const Color(0xFFF28C38);
  c.drawRect(Rect.fromLTWH(kotak.left, kotak.top + kotak.height * 0.42, kotak.width, s * 0.1), cat);
  cat.color = const Color(0xFF7B4A2E);
  c.drawCircle(Offset(0, s * 0.78), s * 0.15, cat);

  // Lengan pengendara
  final lengan = Paint()
    ..color = const Color(0xFFD65F1C)
    ..strokeWidth = s * 0.2
    ..strokeCap = StrokeCap.round;
  c.drawLine(Offset(-s * 0.4, -s * 0.05), Offset(-s * 0.64, -s * 0.58), lengan);
  c.drawLine(Offset(s * 0.4, -s * 0.05), Offset(s * 0.64, -s * 0.58), lengan);

  // Bahu / badan pengendara
  cat.color = const Color(0xFFD65F1C);
  c.drawOval(Rect.fromCenter(center: Offset(0, s * 0.02), width: s * 1.0, height: s * 0.58), cat);

  // Helm
  cat.color = Colors.white;
  c.drawCircle(Offset(0, -s * 0.22), s * 0.33, cat);
  cat.color = const Color(0xFFF28C38);
  c.drawRect(Rect.fromCenter(center: Offset(0, -s * 0.22), width: s * 0.12, height: s * 0.62), cat);
}

/// Motor ngebut ke kanan dengan garis-garis angin (untuk layar memuat).
class MotorNgebut extends CustomPainter {
  final double t; // 0..1 berulang
  MotorNgebut(this.t);

  @override
  void paint(Canvas c, Size size) {
    final s = size.height * 0.2;
    final tengah = Offset(size.width * 0.58, size.height * 0.5);

    // Garis angin bergerak ke kiri
    final angin = Paint()
      ..color = Warna.karamel.withAlpha(120)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.28 + i * 0.15);
      final geser = ((t + i * 0.27) % 1.0) * size.width * 0.45;
      final x = size.width * 0.42 - geser;
      final pjg = size.width * (0.12 + (i % 2) * 0.06);
      c.drawLine(Offset(x, y), Offset(x - pjg, y), angin);
    }

    // Jalan
    final jalan = Paint()
      ..color = Warna.garis
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(size.width * 0.08, size.height * 0.88), Offset(size.width * 0.92, size.height * 0.88), jalan);

    // Motor sedikit memantul
    c.save();
    c.translate(tengah.dx, tengah.dy + math.sin(t * math.pi * 2) * 2.5);
    c.rotate(math.pi / 2); // menghadap ke kanan
    lukisMotor(c, s);
    c.restore();
  }

  @override
  bool shouldRepaint(MotorNgebut old) => old.t != t;
}

/// Peta jalan dari atas + motor yang berjalan mengikuti rute ([t] = 0..1).
class PetaMotor extends CustomPainter {
  final double t;
  final bool gelap;
  PetaMotor(this.t, {this.gelap = false});

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    final m = math.min(w, h);
    final cx = w / 2, cy = h / 2;
    final besar = math.max(w, h) * 2;

    final warnaJalan = gelap ? const Color(0xFF2E231C) : const Color(0xFFEFEAE5);
    final warnaBlok = gelap ? const Color(0xFF221913) : const Color(0xFFF8F5F2);
    final warnaGaris = gelap ? const Color(0xFF3A2C24) : Colors.white;

    c.save();
    // Peta sedikit miring supaya terasa hidup
    c.translate(cx, cy);
    c.rotate(-0.32);
    // Diperkecil sedikit & digeser ke kanan supaya kafe di kiri tetap kelihatan
    c.scale(0.86);
    c.translate(-cx + m * 0.16, -cy - m * 0.02);

    final lebarJalan = m * 0.15;
    final xKiri = cx - m * 0.3;
    final xKanan = cx + m * 0.34;
    final yJalan = cy + m * 0.2;
    final yAtas = cy - m * 0.34;

    // Blok bangunan di sela jalan
    final blok = Paint()..color = warnaBlok;
    for (final r in [
      Rect.fromLTRB(xKiri + lebarJalan * 0.8, yAtas + lebarJalan * 0.7, cx - lebarJalan * 0.8, yJalan - lebarJalan * 0.8),
      Rect.fromLTRB(cx + lebarJalan * 0.8, yAtas + lebarJalan * 0.7, xKanan - lebarJalan * 0.5, yJalan - lebarJalan * 0.8),
      Rect.fromLTRB(xKiri + lebarJalan * 0.8, yJalan + lebarJalan * 0.8, cx - lebarJalan * 0.8, yJalan + m * 0.5),
      Rect.fromLTRB(xKiri - m * 0.5, yAtas + lebarJalan * 0.7, xKiri - lebarJalan * 0.8, yJalan - lebarJalan * 0.8),
    ]) {
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(m * 0.03)), blok);
    }

    // Jalan-jalan
    final jalan = Paint()
      ..color = warnaJalan
      ..strokeWidth = lebarJalan
      ..strokeCap = StrokeCap.butt;
    c.drawLine(Offset(xKiri, -besar), Offset(xKiri, besar), jalan);
    c.drawLine(Offset(cx, -besar), Offset(cx, besar), jalan);
    c.drawLine(Offset(-besar, yJalan), Offset(besar, yJalan), jalan);
    jalan.strokeWidth = lebarJalan * 0.55;
    c.drawLine(Offset(-besar, yAtas), Offset(besar, yAtas), jalan);
    c.drawLine(Offset(xKanan, yAtas), Offset(xKanan, besar), jalan);

    // Garis putus-putus tengah jalan utama
    final putus = Paint()
      ..color = warnaGaris
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var y = -besar; y < besar; y += 26) {
      c.drawLine(Offset(cx, y), Offset(cx, y + 12), putus);
    }

    // ---------- Kafe Butter & Bean (titik berangkat) ----------
    final yMulai = cy + m * 0.42;
    final kafe = Rect.fromLTRB(xKiri - lebarJalan * 0.6 - m * 0.28, yMulai - m * 0.15, xKiri - lebarJalan * 0.6, yMulai + m * 0.15);
    _lukisKafe(c, kafe, m, gelap);

    // ---------- Rumah pembeli (tujuan) ----------
    final ySelesai = cy - m * 0.12;
    final rumah = Rect.fromLTRB(cx + lebarJalan * 0.6, ySelesai - m * 0.1, cx + lebarJalan * 0.6 + m * 0.22, ySelesai + m * 0.1);
    _lukisRumah(c, rumah, m);

    // Rute motor: dari depan kafe naik, belok kanan, lalu naik ke depan rumah
    final r = lebarJalan * 0.9;
    final rute = Path()
      ..moveTo(xKiri, yMulai)
      ..lineTo(xKiri, yJalan + r)
      ..quadraticBezierTo(xKiri, yJalan, xKiri + r, yJalan)
      ..lineTo(cx - r, yJalan)
      ..quadraticBezierTo(cx, yJalan, cx, yJalan - r)
      ..lineTo(cx, ySelesai);

    final ukur = rute.computeMetrics().first;
    final jarak = ukur.length * t.clamp(0.0, 1.0);

    // Jejak oranye di belakang motor
    c.drawPath(
      ukur.extractPath(0, jarak),
      Paint()
        ..color = const Color(0x66F28C38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Pin tujuan di atas rumah (membesar saat motor tiba)
    final tiba = ((t - 0.85) / 0.15).clamp(0.0, 1.0);
    final pin = Offset(rumah.center.dx, rumah.top - m * 0.05);
    c.drawCircle(pin, m * (0.035 + 0.025 * tiba), Paint()..color = Color.fromARGB((60 * (1 - tiba * 0.5)).round(), 242, 140, 56));
    c.drawCircle(pin, m * 0.018, Paint()..color = const Color(0xFFF28C38));

    // Motor
    final tg = ukur.getTangentForOffset(math.max(jarak, 0.01));
    if (tg != null) {
      c.save();
      c.translate(tg.position.dx, tg.position.dy);
      c.rotate(math.atan2(tg.vector.dy, tg.vector.dx) + math.pi / 2);
      lukisMotor(c, m * 0.045);
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(PetaMotor old) => old.t != t || old.gelap != gelap;
}

/// Kafe dilihat dari atas: atap krem, kanopi bergaris oranye-putih
/// menghadap jalan, dan papan bundar bergambar cangkir.
void _lukisKafe(Canvas c, Rect r, double m, bool gelap) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(m * 0.025));
  c.drawRRect(rr.shift(Offset(m * 0.012, m * 0.016)), Paint()..color = const Color(0x1F000000));
  c.drawRRect(rr, Paint()..color = gelap ? const Color(0xFF5A3A28) : const Color(0xFFFFE6CC));

  // Kanopi bergaris di sisi kanan (menghadap jalan)
  final lebarKanopi = r.width * 0.26;
  final kanopi = Rect.fromLTRB(r.right - lebarKanopi, r.top, r.right, r.bottom);
  final jumlah = 7;
  final tinggi = kanopi.height / jumlah;
  for (var i = 0; i < jumlah; i++) {
    c.drawRect(
      Rect.fromLTWH(kanopi.left, kanopi.top + i * tinggi, kanopi.width, tinggi),
      Paint()..color = i.isEven ? const Color(0xFFF28C38) : Colors.white,
    );
  }
  c.drawLine(Offset(kanopi.left, kanopi.top), Offset(kanopi.left, kanopi.bottom),
      Paint()
        ..color = const Color(0x22000000)
        ..strokeWidth = 1.5);

  // Papan bundar bergambar cangkir
  final p = Offset(r.left + (r.width - lebarKanopi) / 2, r.center.dy);
  final rp = m * 0.055;
  c.drawCircle(p, rp, Paint()..color = const Color(0xFF7B4A2E));
  c.drawCircle(p, rp * 0.55, Paint()..color = Colors.white);
  c.drawCircle(p, rp * 0.38, Paint()..color = const Color(0xFFC08A5B));
  c.drawCircle(Offset(p.dx + rp * 0.62, p.dy), rp * 0.16,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = rp * 0.12);
}

/// Rumah pembeli dilihat dari atas: atap peach dengan bubungan di tengah.
void _lukisRumah(Canvas c, Rect r, double m) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(m * 0.015));
  c.drawRRect(rr.shift(Offset(m * 0.012, m * 0.016)), Paint()..color = const Color(0x1F000000));
  c.drawRRect(rr, Paint()..color = const Color(0xFFF7B385));
  // Sisi atap yang lebih gelap
  c.drawRect(Rect.fromLTRB(r.left, r.center.dy, r.right, r.bottom), Paint()..color = const Color(0xFFEE9A66));
  c.drawLine(Offset(r.left, r.center.dy), Offset(r.right, r.center.dy),
      Paint()
        ..color = const Color(0xFFD9784A)
        ..strokeWidth = 2);
  // Pintu kecil menghadap jalan
  c.drawRect(Rect.fromLTWH(r.left - m * 0.012, r.center.dy - m * 0.025, m * 0.014, m * 0.05),
      Paint()..color = const Color(0xFF7B4A2E));
}
