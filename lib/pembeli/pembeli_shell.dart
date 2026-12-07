import 'package:flutter/material.dart';

import '../widgets/kerangka.dart';
import 'akun_page.dart';
import 'beranda_page.dart';
import 'menu_page.dart';
import 'pesanan_page.dart';
import 'poin_page.dart';

// =====================================================================
//  MENU PEMBELI: Beranda · Menu · Pesanan · Poin · Akun
// =====================================================================

class TabPembeli {
  static const beranda = 0;
  static const menu = 1;
  static const pesanan = 2;
  static const poin = 3;
  static const akun = 4;
}

final ValueNotifier<int> tabPembeli = ValueNotifier(TabPembeli.beranda);

/// Kategori / kata kunci yang dipilih dari Beranda (dipakai halaman Menu).
final ValueNotifier<String?> kategoriDipilih = ValueNotifier(null);
final ValueNotifier<String> cariMenu = ValueNotifier('');

void bukaTabPembeli(int t, {String? kategori, String? cari}) {
  if (kategori != null) kategoriDipilih.value = kategori;
  if (cari != null) cariMenu.value = cari;
  tabPembeli.value = t;
}

class PembeliShell extends StatelessWidget {
  const PembeliShell({super.key});

  @override
  Widget build(BuildContext context) => Kerangka(
        tab: tabPembeli,
        menu: const [
          ItemMenu(Icons.home_outlined, Icons.home_rounded, 'Beranda', BerandaPage()),
          ItemMenu(Icons.coffee_outlined, Icons.coffee_rounded, 'Menu', MenuPage()),
          ItemMenu(Icons.receipt_long_outlined, Icons.receipt_long, 'Pesanan', PesananPage()),
          ItemMenu(Icons.stars_outlined, Icons.stars_rounded, 'Poin', PoinPage()),
          ItemMenu(Icons.person_outline, Icons.person, 'Akun', AkunPage()),
        ],
      );
}
