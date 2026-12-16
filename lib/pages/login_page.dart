import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/animasi.dart';
import '../models/menu.dart';
import '../data/foto_bawaan.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/motor_antar.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  MASUK & DAFTAR
//  HP     : kepala peach + gambar cangkir & croissant mengambang,
//           lembar putih berisi kolom pil, tombol oranye, Google.
//  Laptop : panel oranye di kiri, form di kanan.
//  Saat proses masuk: layar buram + motor kurir ngebut.
// =====================================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _daftar = false;
  bool _sembunyi = true;
  bool _proses = false;
  bool _ingat = true;
  String? _error;

  late final AnimationController _muncul =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();
  late final AnimationController _ambang =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _muncul.dispose();
    _ambang.dispose();
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    var err = AuthService.cekIsian(_email.text, _sandi.text, nama: _daftar ? _nama.text : null);
    if (err == null) {
      setState(() {
        _proses = true;
        _error = null;
      });
      err = _daftar
          ? await AuthService.instance.daftar(_nama.text, _email.text, _sandi.text)
          : await AuthService.instance.masuk(_email.text, _sandi.text);
    }
    if (mounted) {
      setState(() {
        _proses = false;
        _error = err;
      });
    }
  }

  /// Lembar "Lupa kata sandi": kirim email untuk membuat sandi baru.
  Future<void> _lupaSandi() async {
    final email = TextEditingController(text: _email.text.trim());
    var proses = false;
    String? error;
    var terkirim = false;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLokal) => Padding(
          padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: terkirim
                ? Column(
                    key: const ValueKey('terkirim'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(color: Warna.kopiMuda, shape: BoxShape.circle),
                        child: Icon(Icons.mark_email_read_rounded, size: 42, color: Warna.kopi),
                      ),
                      const SizedBox(height: 14),
                      Text('Cek email kamu', style: Huruf.judul(24)),
                      const SizedBox(height: 6),
                      Text(
                        'Kalau ${email.text.trim()} terdaftar, link untuk membuat kata sandi baru '
                        'sudah dikirim. Cek juga folder Spam.',
                        textAlign: TextAlign.center,
                        style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.5),
                      ),
                      const SizedBox(height: 18),
                      TombolUtama(teks: 'Oke', panah: false, onPressed: () => Navigator.pop(ctx)),
                    ],
                  )
                : Column(
                    key: const ValueKey('isi'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lupa kata sandi?', style: Huruf.judul(24)),
                      const SizedBox(height: 4),
                      Text('Masukkan email akunmu, kami kirim link untuk membuat sandi baru.',
                          style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.45)),
                      const SizedBox(height: 16),
                      KotakInput(
                        ikon: Icons.mail_outline,
                        label: 'Email',
                        petunjuk: 'nama@email.com',
                        controller: email,
                        jenisKeyboard: TextInputType.emailAddress,
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 10),
                        Text(error!, style: Huruf.isi(13.5, warna: Warna.merah)),
                      ],
                      const SizedBox(height: 16),
                      TombolUtama(
                        teks: proses ? 'Mengirim...' : 'Kirim link',
                        panah: false,
                        onPressed: proses
                            ? null
                            : () async {
                                setLokal(() {
                                  proses = true;
                                  error = null;
                                });
                                final e = await AuthService.instance.lupaSandi(email.text);
                                setLokal(() {
                                  proses = false;
                                  error = e;
                                  terkirim = e == null;
                                });
                              },
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _google() async {
    setState(() {
      _proses = true;
      _error = null;
    });
    final err = await AuthService.instance.masukGoogle();
    if (mounted) {
      setState(() {
        _proses = false;
        _error = err;
      });
    }
  }

  /// Membungkus widget supaya muncul pelan dari bawah (urutan = giliran).
  Widget _naik(int urutan, Widget child, {double geser = 28}) {
    final mulai = math.min(urutan * 0.08, 0.6);
    final anim = CurvedAnimation(
      parent: _muncul,
      curve: Interval(mulai, math.min(mulai + 0.4, 1.0), curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, c) => Opacity(
        opacity: anim.value,
        child: Transform.translate(offset: Offset(0, geser * (1 - anim.value)), child: c),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!layarLebar(context)) return _tataHp();
    return Scaffold(
      body: Row(
        children: [
          Expanded(flex: 11, child: _panelFoto(besar: true)),
          Expanded(
            flex: 9,
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(48),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _form(),
                    ),
                  ),
                ),
                const Positioned(top: 16, right: 16, child: TombolTema()),
              ],
            ),
          ),
        ],
      ),
    ).berlapis(_proses);
  }

  Widget _tataHp() {
    final tinggi = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: Warna.kartu,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 300, width: double.infinity, child: _kepalaHp()),
                // Lembar putih membulat yang menimpa kepala
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: tinggi - 270),
                  transform: Matrix4.translationValues(0, -30, 0),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                  decoration: BoxDecoration(
                    color: Warna.kartu,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  child: _form(),
                ),
              ],
            ),
          ),
          const Positioned(top: 0, right: 4, child: SafeArea(child: TombolTema())),
        ],
      ),
    ).berlapis(_proses);
  }

  /// Kepala peach: logo kecil di kiri atas, cangkir & croissant mengambang di kanan.
  Widget _kepalaHp() {
    final gelap = Tema.instance.gelap;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gelap
              ? const [Color(0xFF3D2B1D), Color(0xFF2A1B14)]
              : const [Color(0xFFFFF4EA), Color(0xFFFFD6AE)],
        ),
      ),
      child: Stack(
        children: [
          // Gambar besar di kanan
          Positioned(
            right: -6,
            bottom: 34,
            width: 215,
            height: 215,
            child: _naik(
              1,
              AnimatedBuilder(
                animation: _ambang,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, math.sin(_ambang.value * 2 * math.pi) * 6),
                  child: child,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Foto asli dalam lingkaran berbingkai putih
                    Positioned(
                      left: 18,
                      top: 8,
                      width: 190,
                      height: 190,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 6),
                          boxShadow: const [
                            BoxShadow(color: Color(0x33D65F1C), blurRadius: 24, offset: Offset(0, 10)),
                          ],
                        ),
                        child: ClipOval(
                          child: FotoMenu(
                            fotoKepala,
                            cadangan: CustomPaint(painter: LukisMenu(Gambar.kopiPanas, 0, uap: _ambang)),
                          ),
                        ),
                      ),
                    ),
                    // Lencana kecil
                    Positioned(
                      left: 0,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Warna.kartu,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: bayangLembut,
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.local_fire_department_rounded, size: 16, color: Warna.karamel),
                          const SizedBox(width: 4),
                          Text('Fresh tiap pagi', style: Huruf.isi(12, tebal: FontWeight.w700, warna: Warna.judul)),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
              geser: 0,
            ),
          ),
          // Logo kecil
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: _naik(
                0,
                Row(children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: Warna.karamel, shape: BoxShape.circle),
                    child: const Icon(Icons.coffee_rounded, color: Colors.white, size: 19),
                  ),
                  const SizedBox(width: 9),
                  Text('Butter ', style: Huruf.serif(20, warna: Warna.judul)),
                  Text('& Bean', style: Huruf.serif(20, warna: Warna.karamel)),
                ]),
              ),
            ),
          ),
          // Kalimat pendek di kiri bawah
          Positioned(
            left: 24,
            bottom: 62,
            width: 150,
            child: _naik(
              2,
              Text('Roti hangat & kopi enak, tinggal pesan.',
                  style: Huruf.isi(14, tebal: FontWeight.w500, warna: Warna.abu, tinggi: 1.45)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  //  Panel atas: foto sampul / warna kopi + biji kopi + cangkir beruap
  // ---------------------------------------------------------------

  Widget _panelFoto({required bool besar}) {
    final fitur = [
      (Icons.coffee_rounded, 'Kopi diracik sesuai seleramu'),
      (Icons.bakery_dining_rounded, 'Roti & kue fresh tiap pagi'),
      (Icons.stars_rounded, 'Kumpulkan poin, tukar hadiah'),
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: gradasiKopi(radius: 0)),
        // Foto sampul (assets/menu/sampul.jpg) kalau ada, ditimpa oranye transparan.
        const FotoMenu('sampul.jpg', cadangan: SizedBox()),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xB3FFB45E), Color(0xCCF58F3B), Color(0xE6EC6F2D)],
            ),
          ),
        ),
        LatarBiji(jumlah: besar ? 22 : 14),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(besar ? 64 : 28, 24, besar ? 64 : 28, besar ? 24 : 46),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: besar ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                _naik(
                  0,
                  AnimatedBuilder(
                    animation: _ambang,
                    builder: (context, child) {
                      final t = _ambang.value * 2 * math.pi;
                      return Transform.translate(
                        offset: Offset(0, math.sin(t) * 6),
                        child: Transform.rotate(angle: math.sin(t / 2) * 0.05, child: child),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(besar ? 18 : 14),
                      decoration: BoxDecoration(
                        color: const Color(0x1FFFFFFF),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x40FFFFFF), width: 1.5),
                      ),
                      child: SizedBox(
                        width: besar ? 96 : 76,
                        height: besar ? 96 : 76,
                        child: CustomPaint(
                          painter: LukisMenu(Gambar.kopiPanas, 0, uap: _ambang),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: besar ? 26 : 14),
                _naik(
                  1,
                  Text('Butter & Bean',
                      style: Huruf.serif(besar ? 56 : 40, warna: Colors.white)),
                ),
                const SizedBox(height: 10),
                _naik(
                  2,
                  Container(
                    width: 90,
                    height: 2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(
                        colors: besar
                            ? const [Color(0xFFF2C98A), Color(0x00F2C98A)]
                            : const [Color(0x00F2C98A), Color(0xFFF2C98A), Color(0x00F2C98A)],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _naik(
                  3,
                  Text(
                    'Roti hangat & kopi enak, tinggal pesan.',
                    textAlign: besar ? TextAlign.start : TextAlign.center,
                    style: Huruf.isi(besar ? 18 : 15, warna: const Color(0xFFFFF3E6), tinggi: 1.5),
                  ),
                ),
                if (besar) ...[
                  const SizedBox(height: 40),
                  for (var i = 0; i < fitur.length; i++)
                    _naik(
                      4 + i,
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0x1AFFFFFF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0x26FFFFFF)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(fitur[i].$1, color: Colors.white, size: 22),
                              const SizedBox(width: 12),
                              Text(fitur[i].$2,
                                  style: Huruf.isi(15, tebal: FontWeight.w600, warna: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                      geser: 0,
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  //  Form masuk / daftar
  // ---------------------------------------------------------------

  Widget _form() {
    const durasi = Duration(milliseconds: 350);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _naik(
          3,
          AnimatedSwitcher(
            duration: durasi,
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a),
                child: c,
              ),
            ),
            child: Text(_daftar ? 'Buat akun baru' : 'Selamat datang kembali',
                key: ValueKey(_daftar), style: Huruf.isi(24, tebal: FontWeight.w700, warna: Warna.judul)),
          ),
        ),
        const SizedBox(height: 4),
        _naik(
          4,
          AnimatedSwitcher(
            duration: durasi,
            child: Text(
              _daftar ? 'Daftar untuk mulai memesan.' : 'Masuk untuk melanjutkan pesananmu.',
              key: ValueKey(_daftar),
              style: Huruf.isi(14, warna: Warna.abu),
            ),
          ),
        ),
        const SizedBox(height: 22),
        AnimatedSize(
          duration: durasi,
          curve: Curves.easeOutCubic,
          child: AnimatedSwitcher(
            duration: durasi,
            child: _daftar
                ? Padding(
                    key: const ValueKey('nama'),
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _Isian(ikon: Icons.person_outline, petunjuk: 'Nama lengkap', controller: _nama),
                  )
                : const SizedBox(key: ValueKey('kosong'), width: double.infinity),
          ),
        ),
        _naik(
          5,
          _Isian(
            ikon: Icons.mail_outline,
            petunjuk: 'Email',
            controller: _email,
            jenis: TextInputType.emailAddress,
          ),
        ),
        const SizedBox(height: 14),
        _naik(
          6,
          _Isian(
            ikon: Icons.lock_outline,
            petunjuk: _daftar ? 'Kata sandi (min. 6 karakter)' : 'Kata sandi',
            controller: _sandi,
            sembunyi: _sembunyi,
            onSubmitted: (_) => _kirim(),
            ujung: IconButton(
              onPressed: () => setState(() => _sembunyi = !_sembunyi),
              icon: Icon(
                _sembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Warna.abu,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Ingat saya  ·  Lupa kata sandi?
        _naik(
          6,
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _ingat = !_ingat),
                behavior: HitTestBehavior.opaque,
                child: Row(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _ingat ? Warna.karamel : Colors.transparent,
                      border: Border.all(color: _ingat ? Warna.karamel : Warna.samar, width: 1.6),
                    ),
                    child: _ingat ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                  ),
                  const SizedBox(width: 8),
                  Text('Ingat saya', style: Huruf.isi(13, warna: Warna.abu)),
                ]),
              ),
              const Spacer(),
              if (!_daftar)
                GestureDetector(
                  onTap: _proses ? null : _lupaSandi,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Text('Lupa kata sandi?',
                        style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
                  ),
                ),
            ],
          ),
        ),
        AnimatedSize(
          duration: durasi,
          child: _error == null
              ? const SizedBox(height: 20, width: double.infinity)
              : _Goyang(
                  key: ValueKey(_error),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12, bottom: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Warna.merahMuda,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(children: [
                      Icon(Icons.error_outline, color: Warna.merah, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: Huruf.isi(13, warna: Warna.merah))),
                    ]),
                  ),
                ),
        ),
        _naik(
          7,
          _Membal(
            child: _TombolOranye(
              teks: _daftar ? 'Daftar' : 'Masuk',
              onTap: _proses ? null : _kirim,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _naik(
          8,
          Row(children: [
            Expanded(child: Divider(color: Warna.garis)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Atau lanjut dengan', style: Huruf.isi(12.5, warna: Warna.abu)),
            ),
            Expanded(child: Divider(color: Warna.garis)),
          ]),
        ),
        const SizedBox(height: 16),
        _naik(
          8,
          Material(
            color: Warna.abuMuda,
            borderRadius: BorderRadius.circular(30),
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: _proses ? null : _google,
              child: SizedBox(
                height: 52,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('G', style: Huruf.isi(19, tebal: FontWeight.w700, warna: const Color(0xFF4285F4))),
                    const SizedBox(width: 10),
                    Text('Google', style: Huruf.isi(15, tebal: FontWeight.w600, warna: Warna.teks)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _naik(
          9,
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(_daftar ? 'Sudah punya akun? ' : 'Belum punya akun? ',
                    style: Huruf.isi(13.5, warna: Warna.abu)),
                GestureDetector(
                  onTap: () => setState(() {
                    _daftar = !_daftar;
                    _error = null;
                  }),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Text(_daftar ? 'Masuk' : 'Daftar',
                        style: Huruf.isi(13.5, tebal: FontWeight.w700, warna: Warna.judul)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================================
//  Kolom isian berbentuk pil: abu muda, bergaris oranye saat diketik
// =====================================================================

class _Isian extends StatefulWidget {
  final IconData ikon;
  final String petunjuk;
  final TextEditingController controller;
  final TextInputType? jenis;
  final bool sembunyi;
  final Widget? ujung;
  final ValueChanged<String>? onSubmitted;

  const _Isian({
    required this.ikon,
    required this.petunjuk,
    required this.controller,
    this.jenis,
    this.sembunyi = false,
    this.ujung,
    this.onSubmitted,
  });

  @override
  State<_Isian> createState() => _IsianState();
}

class _IsianState extends State<_Isian> {
  final _fokus = FocusNode();

  @override
  void initState() {
    super.initState();
    _fokus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aktif = _fokus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.fromLTRB(18, 0, widget.ujung == null ? 18 : 4, 0),
      decoration: BoxDecoration(
        color: aktif ? Warna.kartu : Warna.abuMuda,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: aktif ? Warna.karamel : Colors.transparent, width: 1.6),
      ),
      child: Row(
        children: [
          Icon(widget.ikon, size: 20, color: aktif ? Warna.karamel : Warna.abu),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              focusNode: _fokus,
              controller: widget.controller,
              keyboardType: widget.jenis,
              obscureText: widget.sembunyi,
              onSubmitted: widget.onSubmitted,
              style: Huruf.isi(15),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                hintText: widget.petunjuk,
                hintStyle: Huruf.isi(15, warna: Warna.samar),
              ),
            ),
          ),
          if (widget.ujung != null) widget.ujung!,
        ],
      ),
    );
  }
}

/// Tombol pil bergradasi oranye.
class _TombolOranye extends StatelessWidget {
  final String teks;
  final VoidCallback? onTap;
  const _TombolOranye({required this.teks, this.onTap});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(colors: [Color(0xFFFF9A45), Color(0xFFEC6F2D)]),
          boxShadow: const [BoxShadow(color: Color(0x40EC6F2D), blurRadius: 18, offset: Offset(0, 8))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: onTap,
            child: SizedBox(
              height: 54,
              width: double.infinity,
              child: Center(
                child: Text(teks, style: Huruf.isi(16, tebal: FontWeight.w700, warna: Colors.white)),
              ),
            ),
          ),
        ),
      );
}

// =====================================================================
//  Layar "Sedang masuk...": latar buram + motor kurir ngebut
// =====================================================================

extension _Lapisan on Widget {
  /// Menumpuk layar memuat di atas halaman saat [aktif].
  Widget berlapis(bool aktif) => Stack(
        children: [
          this,
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !aktif,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: aktif ? const _LayarMasuk() : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      );
}

class _LayarMasuk extends StatefulWidget {
  const _LayarMasuk();

  @override
  State<_LayarMasuk> createState() => _LayarMasukState();
}

class _LayarMasukState extends State<_LayarMasuk> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
          child: Container(
            color: Warna.kartu.withAlpha(150),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 170,
                  height: 110,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) => CustomPaint(painter: MotorNgebut(_c.value)),
                  ),
                ),
                const SizedBox(height: 10),
                Text('Sedang masuk...', style: Huruf.isi(15, tebal: FontWeight.w600, warna: Warna.judul)),
              ],
            ),
          ),
        ),
      );
}

// =====================================================================
//  Efek-efek kecil
// =====================================================================

/// Tombol membesar sedikit saat disorot, mengecil saat ditekan.
class _Membal extends StatefulWidget {
  final Widget child;
  const _Membal({required this.child});

  @override
  State<_Membal> createState() => _MembalState();
}

class _MembalState extends State<_Membal> {
  bool _tekan = false;
  bool _arah = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _arah = true),
        onExit: (_) => setState(() => _arah = false),
        child: Listener(
          onPointerDown: (_) => setState(() => _tekan = true),
          onPointerUp: (_) => setState(() => _tekan = false),
          onPointerCancel: (_) => setState(() => _tekan = false),
          child: AnimatedScale(
            scale: _tekan ? 0.96 : (_arah ? 1.02 : 1),
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      );
}

/// Menggoyang isinya ke kiri-kanan sekali (untuk pesan error).
class _Goyang extends StatelessWidget {
  final Widget child;
  const _Goyang({super.key, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 450),
        builder: (context, t, c) => Transform.translate(
          offset: Offset(math.sin(t * math.pi * 6) * 8 * (1 - t), 0),
          child: Opacity(opacity: math.min(1.0, math.max(0.0, t)), child: c),
        ),
        child: child,
      );
}

/// Akun yang dinonaktifkan admin.
class NonaktifPage extends StatelessWidget {
  const NonaktifPage({super.key});

  @override
  Widget build(BuildContext context) {
    final akun = AuthService.instance.akun;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.block, size: 56, color: Warna.merah),
                const SizedBox(height: 16),
                Text('Akun dinonaktifkan', textAlign: TextAlign.center, style: Huruf.judul(30)),
                const SizedBox(height: 10),
                Text('Hubungi admin Butter & Bean kalau ini keliru.',
                    textAlign: TextAlign.center,
                    style: Huruf.isi(14.5, warna: Warna.abu, tinggi: 1.5)),
                const SizedBox(height: 8),
                Text(akun?.email ?? '', style: Huruf.isi(13.5, tebal: FontWeight.w600)),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: AuthService.instance.keluar,
                  child: const Text('Keluar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
