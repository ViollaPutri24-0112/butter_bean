import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../models/menu.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi_menu.dart';

// =====================================================================
//  PERKENALAN (3 slide "Mulai") - tampil sekali saat pertama dibuka
// =====================================================================

/// Menyimpan apakah perkenalan sudah pernah dilihat.
class StatusPerkenalan extends ChangeNotifier {
  StatusPerkenalan._();
  static final StatusPerkenalan instance = StatusPerkenalan._();

  bool sudah = false;

  Future<void> muat() async {
    try {
      final p = await SharedPreferences.getInstance();
      sudah = p.getBool('bbSudahPerkenalan') ?? false;
    } catch (_) {}
  }

  Future<void> selesai() async {
    sudah = true;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('bbSudahPerkenalan', true);
    } catch (_) {}
  }
}

class PerkenalanPage extends StatefulWidget {
  const PerkenalanPage({super.key});

  @override
  State<PerkenalanPage> createState() => _PerkenalanPageState();
}

class _PerkenalanPageState extends State<PerkenalanPage> {
  final _halaman = PageController();
  double _posisi = 0;

  static const _slide = [
    ('Kopi diracik\nsesuai seleramu', 'Atur ukuran, susu, gula, dan shot sendiri.'),
    ('Roti & kue\nfresh tiap pagi', 'Dipanggang setiap hari dengan mentega asli.'),
    ('Pesan, kumpulkan\npoin, nikmati', 'Ambil sendiri atau diantar, poin terus bertambah.'),
  ];

  @override
  void initState() {
    super.initState();
    _halaman.addListener(() => setState(() => _posisi = _halaman.page ?? 0));
  }

  @override
  void dispose() {
    _halaman.dispose();
    super.dispose();
  }

  Widget _ilustrasi(int i) {
    final gambar = [Gambar.kopiPanas, Gambar.croissant, Gambar.esKopi][i];
    final lencana = [Icons.coffee_rounded, Icons.bakery_dining_rounded, Icons.stars_rounded][i];
    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1FFFFFFF),
              border: Border.all(color: const Color(0x33FFFFFF), width: 1.5),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: ClipOval(child: GambarMenu(gambar, ukuran: 182, radius: 100, hidup: true)),
          ),
          Positioned(
            right: 8,
            bottom: 14,
            child: Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(color: Color(0xFFC8834A), shape: BoxShape.circle),
              child: Icon(lencana, color: Colors.white, size: 26),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final terakhir = _posisi > _slide.length - 1.5;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              // ---------- Bagian atas: latar toska melengkung + ilustrasi ----------
              Expanded(
                flex: 6,
                child: ClipPath(
                  clipper: const OmbakClipper(tinggi: 60),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF8A5A40), Color(0xFF5B3A29), Color(0xFF3B2418)],
                      ),
                    ),
                    child: Stack(
                      children: [
                        const Positioned.fill(child: LatarBiji(jumlah: 14)),
                        SafeArea(
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                                child: Row(
                                  children: [
                                    const LogoKafe(ukuran: 26, warna: Colors.white),
                                    const Spacer(),
                                    if (!terakhir)
                                      TextButton(
                                        onPressed: StatusPerkenalan.instance.selesai,
                                        child: Text('Lewati',
                                            style: Huruf.isi(14, tebal: FontWeight.w600, warna: Colors.white)),
                                      ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: PageView.builder(
                                  controller: _halaman,
                                  itemCount: _slide.length,
                                  itemBuilder: (context, i) {
                                    // ilustrasi mengecil & memudar saat digeser
                                    final jarak = (_posisi - i).abs().clamp(0.0, 1.0);
                                    return Opacity(
                                      opacity: 1 - jarak * 0.6,
                                      child: Transform.scale(
                                        scale: 1 - jarak * 0.25,
                                        child: Center(child: _ilustrasi(i)),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------- Bagian bawah: judul, keterangan, titik, tombol ----------
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          transitionBuilder: (c, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(a),
                              child: c,
                            ),
                          ),
                          child: Column(
                            key: ValueKey(_posisi.round()),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_slide[_posisi.round()].$1, style: Huruf.judul(34)),
                              const SizedBox(height: 10),
                              Text(_slide[_posisi.round()].$2,
                                  style: Huruf.isi(15.5, warna: Warna.abu, tinggi: 1.5)),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          // titik penanda slide
                          for (var i = 0; i < _slide.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(right: 6),
                              width: _posisi.round() == i ? 26 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _posisi.round() == i ? Warna.kopi : Warna.garis,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          const Spacer(),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: terakhir
                                ? FilledButton(
                                    key: const ValueKey('mulai'),
                                    onPressed: StatusPerkenalan.instance.selesai,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Warna.kopi,
                                      shape: const StadiumBorder(),
                                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                                      textStyle: Huruf.isi(16, tebal: FontWeight.w700),
                                    ),
                                    child: const Text('Mulai Sekarang'),
                                  )
                                : IconButton.filled(
                                    key: const ValueKey('lanjut'),
                                    onPressed: () => _halaman.nextPage(
                                        duration: const Duration(milliseconds: 450),
                                        curve: Curves.easeOutCubic),
                                    style: IconButton.styleFrom(
                                      backgroundColor: Warna.kopi,
                                      fixedSize: const Size(60, 60),
                                    ),
                                    icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                                  ),
                          ),
                        ],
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
