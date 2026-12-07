import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';

// =====================================================================
//  KERANGKA MENU (dipakai admin dan pembeli)
//  Menu selalu di bawah (laptop: melayang di tengah)
// =====================================================================

class ItemMenu {
  final IconData ikon;
  final IconData ikonAktif;
  final String label;
  final Widget halaman;
  final double lebarMaks;
  const ItemMenu(this.ikon, this.ikonAktif, this.label, this.halaman, {this.lebarMaks = 820});
}

class Kerangka extends StatelessWidget {
  final List<ItemMenu> menu;
  final ValueNotifier<int> tab;
  const Kerangka({super.key, required this.menu, required this.tab});

  @override
  Widget build(BuildContext context) {
    final lebar = layarLebar(context);
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, i, _) {
        final isi = IndexedStack(
          index: i,
          children: [
            for (var j = 0; j < menu.length; j++)
              TickerMode(
                enabled: i == j, // tab yang tersembunyi tidak ikut beranimasi (lebih ringan)
                child: _TabMemudar(aktif: i == j, child: Batas(lebarMaks: menu[j].lebarMaks, child: menu[j].halaman)),
              ),
          ],
        );
        return PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) tab.value = 0;
          },
          child: _tampilan(i, isi, lebar),
        );
      },
    );
  }

  /// Bar menu melayang berbentuk pil cokelat tua di bawah layar.
  Widget _tampilan(int i, Widget isi, bool lebar) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(bottom: false, child: Padding(padding: const EdgeInsets.only(bottom: 84), child: isi)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: lebar ? 520 : 600),
              child: _BarPil(menu: menu, aktif: i, onPilih: (v) => tab.value = v),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPil extends StatelessWidget {
  final List<ItemMenu> menu;
  final int aktif;
  final ValueChanged<int> onPilih;
  const _BarPil({required this.menu, required this.aktif, required this.onPilih});

  @override
  Widget build(BuildContext context) => Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(33),
          boxShadow: const [BoxShadow(color: Color(0x2EF28C38), blurRadius: 24, offset: Offset(0, 10))],
        ),
        child: Row(
          children: [
            for (var j = 0; j < menu.length; j++)
              Expanded(
                flex: j == aktif ? 5 : 3,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onPilih(j),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                    decoration: BoxDecoration(
                      color: j == aktif ? Warna.karamel : Colors.transparent,
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(j == aktif ? menu[j].ikonAktif : menu[j].ikon,
                            size: 22, color: j == aktif ? Colors.white : Warna.samar),
                        if (j == aktif) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(menu[j].label,
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Colors.white)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Halaman tab memudar & bergeser sedikit saat dibuka (isinya tetap tersimpan).
class _TabMemudar extends StatelessWidget {
  final bool aktif;
  final Widget child;
  const _TabMemudar({required this.aktif, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: aktif ? 1 : 0,
        duration: Duration(milliseconds: aktif ? 320 : 0),
        curve: Curves.easeOut,
        child: AnimatedSlide(
          offset: aktif ? Offset.zero : const Offset(0, 0.02),
          duration: Duration(milliseconds: aktif ? 320 : 0),
          curve: Curves.easeOutCubic,
          child: child,
        ),
      );
}
