import 'package:flutter/material.dart';

import '../models/menu.dart';
import '../services/data_kafe.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/kartu_menu.dart';
import '../widgets/ui_dasar.dart';
import 'keranjang_page.dart';
import 'pembeli_shell.dart';

// =====================================================================
//  MENU: cari + kategori + daftar menu + bar keranjang
// =====================================================================

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _kategori = '';
  final _cari = TextEditingController();

  @override
  void initState() {
    super.initState();
    kategoriDipilih.addListener(_dariLuar);
    cariMenu.addListener(_dariLuar);
  }

  @override
  void dispose() {
    kategoriDipilih.removeListener(_dariLuar);
    cariMenu.removeListener(_dariLuar);
    _cari.dispose();
    super.dispose();
  }

  /// Kategori / pencarian yang dipilih dari Beranda.
  void _dariLuar() {
    if (!mounted) return;
    setState(() {
      if (kategoriDipilih.value != null) {
        _kategori = kategoriDipilih.value!;
        kategoriDipilih.value = null;
      }
      if (cariMenu.value.isNotEmpty) {
        _cari.text = cariMenu.value;
        _kategori = '';
        cariMenu.value = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataKafe.instance,
      builder: (context, _) {
        final kata = _cari.text.trim().toLowerCase();
        final daftar = DataKafe.instance.menu
            .where((m) => _kategori.isEmpty || m.kategori == _kategori)
            .where((m) => kata.isEmpty || m.nama.toLowerCase().contains(kata) || m.deskripsi.toLowerCase().contains(kata))
            .toList();

        return Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(children: [
                    Expanded(child: Text('Menu', style: Huruf.judul(30))),
                    IconButton(
                      tooltip: 'Keranjang',
                      onPressed: () =>
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KeranjangPage())),
                      icon: const Icon(Icons.shopping_bag_outlined),
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: TextField(
                    controller: _cari,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari kopi, roti, kue...',
                      prefixIcon: Icon(Icons.search_rounded, color: Warna.abu),
                      suffixIcon: _cari.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () => setState(_cari.clear),
                              icon: const Icon(Icons.close_rounded),
                            ),
                      filled: true,
                      fillColor: Warna.kartu,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Warna.garis),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Warna.kopi),
                      ),
                    ),
                  ),
                ),
                // ---------- Tab kategori ----------
                SizedBox(
                  height: 58,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                    children: [
                      for (final k in ['', ...Kategori.semua])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(k.isEmpty ? 'Semua' : k),
                            selected: _kategori == k,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _kategori = k),
                            selectedColor: Warna.kopi,
                            backgroundColor: Warna.kartu,
                            shape: const StadiumBorder(),
                            side: BorderSide(color: _kategori == k ? Warna.kopi : Warna.garis),
                            labelStyle: Huruf.isi(13.5,
                                tebal: FontWeight.w600, warna: _kategori == k ? Colors.white : Warna.teks),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: daftar.isEmpty
                      ? const PesanKosong('Menu tidak ditemukan.', ikon: Icons.search_off_rounded)
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                          itemCount: daftar.length,
                          itemBuilder: (context, i) =>
                              Muncul(urutan: i < 8 ? i : 8, child: BarisMenu(daftar[i])),
                        ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BarKeranjang(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KeranjangPage())),
              ),
            ),
          ],
        );
      },
    );
  }
}
