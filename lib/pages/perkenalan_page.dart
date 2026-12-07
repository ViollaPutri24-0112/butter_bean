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
    final foto = ['cappuccino.jpg', 'croissant.jpg', 'kopi-susu-aren.jpg'][i];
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
            child: ClipOval(child: GambarMenu(gambar, foto: foto, ukuran: 182, radius: 100, hidup: true)),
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
    final sekarang = _posisi.round();
    return Scaffold(
      body: Container(
        decoration: gradasiKopi(radius: 0),
        child: Stack(
          children: [
            const Positioned.fill(child: LatarBiji(jumlah: 16)),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      // ---------- Logo & Lewati ----------
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 10, 10, 0),
                        child: Row(children: [
                          const LogoKafe(ukuran: 26, warna: Colors.white),
                          const Spacer(),
                          AnimatedOpacity(
                            opacity: terakhir ? 0 : 1,
                            duration: const Duration(milliseconds: 250),
                            child: TextButton(
                              onPressed: terakhir ? null : StatusPerkenalan.instance.selesai,
                              child: Text('Lewati',
                                  style: Huruf.isi(14, tebal: FontWeight.w600, warna: const Color(0xFFFFF3E6))),
                            ),
                          ),
                        ]),
                      ),

                      // ---------- Gambar besar bergeser ----------
                      Expanded(
                        child: PageView.builder(
                          controller: _halaman,
                          itemCount: _slide.length,
                          itemBuilder: (context, i) {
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

                      // ---------- Judul & keterangan ----------
                      SizedBox(
                        height: 150,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          transitionBuilder: (c, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(a),
                              child: c,
                            ),
                          ),
                          child: Padding(
                            key: ValueKey(sekarang),
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: Column(children: [
                              Text(_slide[sekarang].$1,
                                  textAlign: TextAlign.center, style: Huruf.serif(32, warna: Colors.white)),
                              const SizedBox(height: 10),
                              Text(_slide[sekarang].$2,
                                  textAlign: TextAlign.center,
                                  style: Huruf.isi(15, warna: const Color(0xFFFFF3E6), tinggi: 1.5)),
                            ]),
                          ),
                        ),
                      ),

                      // ---------- Titik & tombol pil ----------
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 6, 28, 26),
                        child: Column(children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < _slide.length; i++)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: sekarang == i ? 28 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: sekarang == i ? Colors.white : const Color(0x55FFFFFF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: FilledButton(
                              onPressed: terakhir
                                  ? StatusPerkenalan.instance.selesai
                                  : () => _halaman.nextPage(
                                      duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFFD65F1C),
                                shape: const StadiumBorder(),
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: Text(
                                  terakhir ? 'Mulai pesan ☕' : 'Lanjut',
                                  key: ValueKey(terakhir),
                                  style: Huruf.isi(16.5, tebal: FontWeight.w700, warna: const Color(0xFFD65F1C)),
                                ),
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
