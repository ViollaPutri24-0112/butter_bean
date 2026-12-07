import 'package:flutter/material.dart';

import '../widgets/kerangka.dart';
import 'lainnya_admin_page.dart';
import 'menu_admin_page.dart';
import 'pesanan_masuk_page.dart';
import 'rekap_page.dart';

// =====================================================================
//  MENU ADMIN: Pesanan · Menu · Rekap · Lainnya
// =====================================================================

final ValueNotifier<int> tabAdmin = ValueNotifier(0);

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) => Kerangka(
        tab: tabAdmin,
        menu: const [
          ItemMenu(Icons.receipt_long_outlined, Icons.receipt_long, 'Pesanan', PesananMasukPage(), lebarMaks: 900),
          ItemMenu(Icons.restaurant_menu_outlined, Icons.restaurant_menu, 'Menu', MenuAdminPage()),
          ItemMenu(Icons.insights_outlined, Icons.insights, 'Rekap', RekapPage()),
          ItemMenu(Icons.more_horiz_rounded, Icons.more_horiz_rounded, 'Lainnya', LainnyaAdminPage()),
        ],
      );
}
