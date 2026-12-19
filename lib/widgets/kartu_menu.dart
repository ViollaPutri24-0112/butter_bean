import 'package:flutter/material.dart';

import '../models/menu.dart';
import '../pembeli/detail_menu_page.dart';
import '../services/auth_service.dart';
import '../services/keranjang.dart';
import '../theme/app_theme.dart';
import 'ilustrasi_menu.dart';
import 'ulasan.dart';

// =====================================================================
//  KOMPONEN MENU: kartu populer, baris menu, tombol +, bar keranjang
// =====================================================================

void bukaDetailMenu(BuildContext context, Menu m) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailMenuPage(menu: m)));

/// Tombol hati favorit.
class TombolFavorit extends StatelessWidget {
  final String menuId;
  final double ukuran;
  const TombolFavorit(this.menuId, {super.key, this.ukuran = 18});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AuthService.instance,
        builder: (context, _) {
          final fav = AuthService.instance.akun?.favorit.contains(menuId) ?? false;
          return GestureDetector(
            onTap: () => AuthService.instance.gantiFavorit(menuId),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: Warna.kartu.withAlpha(230), shape: BoxShape.circle),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(
                  fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  key: ValueKey(fav),
                  size: ukuran,
                  color: fav ? Warna.merah : Warna.abu,
                ),
              ),
            ),
          );
        },
      );
}

/// Tombol + kecil berwarna kopi.
class TombolTambah extends StatelessWidget {
  final VoidCallback onTap;
  final double ukuran;
  const TombolTambah({super.key, required this.onTap, this.ukuran = 30});

  @override
  Widget build(BuildContext context) => Material(
        color: Warna.kopi,
        borderRadius: BorderRadius.circular(ukuran * 0.33),
        child: InkWell(
          borderRadius: BorderRadius.circular(ukuran * 0.33),
          onTap: onTap,
          child: SizedBox(
            width: ukuran,
            height: ukuran,
            child: Icon(Icons.add_rounded, color: Colors.white, size: ukuran * 0.65),
          ),
        ),
      );
}

/// Kartu menu tegak (dipakai di "Populer sekarang"), gaya marketplace:
/// foto penuh di atas, nama, kategori, ★ nilai (jumlah ulasan), harga.
class KartuMenuPopuler extends StatelessWidget {
  final Menu menu;
  const KartuMenuPopuler(this.menu, {super.key});

  @override
  Widget build(BuildContext context) {
    final cadangan = Container(
      color: Warna.kopiMuda,
      alignment: Alignment.center,
      child: GambarMenu(menu.gambar, ukuran: 110, radius: 0),
    );
    return GestureDetector(
      onTap: () => bukaDetailMenu(context, menu),
      child: Container(
        width: 190,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Warna.garis),
          boxShadow: bayangLembut,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(children: [
              SizedBox(
                height: 150,
                width: double.infinity,
                child: menu.foto.trim().isEmpty ? cadangan : FotoMenu(menu.foto, cadangan: cadangan),
              ),
              Positioned(top: 10, right: 10, child: TombolFavorit(menu.id, ukuran: 18)),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(menu.nama,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: Huruf.isi(15.5, tebal: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(menu.kategori, maxLines: 1, style: Huruf.isi(12.5, warna: Warna.abu)),
                const SizedBox(height: 6),
                BintangMenu(menu.id, ukuran: 12.5, emas: true),
                const SizedBox(height: 8),
                Text(rupiah(menu.harga), style: Huruf.isi(18, tebal: FontWeight.w700, warna: Warna.karamel)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris menu mendatar (dipakai di halaman Menu & Favorit).
class BarisMenu extends StatelessWidget {
  final Menu menu;
  const BarisMenu(this.menu, {super.key});

  @override
  Widget build(BuildContext context) {
    final habis = !menu.tersedia;
    return Opacity(
      opacity: habis ? 0.5 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: habis ? null : () => bukaDetailMenu(context, menu),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Warna.kartu,
            borderRadius: BorderRadius.circular(20),
            boxShadow: bayangLembut,
          ),
          child: Row(
            children: [
              GambarMenu(menu.gambar, foto: menu.foto, ukuran: 76, radius: 16),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(menu.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Huruf.isi(15, tebal: FontWeight.w700)),
                      ),
                      if (menu.populer)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Warna.karamelMuda,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('Favorit',
                              style: Huruf.isi(10, tebal: FontWeight.w700, warna: Warna.karamel)),
                        ),
                    ]),
                    const SizedBox(height: 2),
                    Text(menu.deskripsi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Huruf.isi(12, warna: Warna.abu, tinggi: 1.35)),
                    const SizedBox(height: 4),
                    BintangMenu(menu.id, emas: true),
                    const SizedBox(height: 4),
                    Row(children: [
                      Expanded(
                        child: Text(habis ? 'Habis' : rupiah(menu.harga),
                            style: Huruf.isi(14.5,
                                tebal: FontWeight.w700, warna: habis ? Warna.merah : Warna.kopi)),
                      ),
                      if (!habis) TombolTambah(onTap: () => bukaDetailMenu(context, menu)),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bar "Lihat keranjang" yang muncul di bawah saat keranjang terisi.
class BarKeranjang extends StatelessWidget {
  final VoidCallback onTap;
  const BarKeranjang({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Keranjang.instance,
        builder: (context, _) {
          final k = Keranjang.instance;
          // Dipotong & dipudarkan supaya saat keranjang kosong bar ini
          // benar-benar hilang (tidak mengintip di belakang menu bawah).
          return ClipRect(
            child: IgnorePointer(
            ignoring: k.kosong,
            child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: k.kosong ? 0 : 1,
            child: AnimatedSlide(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            offset: k.kosong ? const Offset(0, 1.6) : Offset.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Material(
                color: Warna.karamel,
                borderRadius: BorderRadius.circular(20),
                elevation: 6,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: k.kosong ? null : onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                    child: Row(children: [
                      const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Lihat keranjang (${k.jumlah})',
                            style: Huruf.isi(15, tebal: FontWeight.w700, warna: Colors.white)),
                      ),
                      Text(rupiah(k.subtotal),
                          style: Huruf.isi(15, tebal: FontWeight.w700, warna: Colors.white)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          ),
          ),
          );
        },
      );
}

/// Pengatur jumlah  −  2  +
class PengaturJumlah extends StatelessWidget {
  final int nilai;
  final ValueChanged<int> onUbah;
  final int minimal;
  const PengaturJumlah({super.key, required this.nilai, required this.onUbah, this.minimal = 0});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Warna.kopiMuda,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: nilai > minimal ? () => onUbah(nilai - 1) : null,
            icon: Icon(Icons.remove_rounded, color: Warna.kopi, size: 18),
          ),
          SizedBox(
            width: 22,
            child: Text('$nilai', textAlign: TextAlign.center, style: Huruf.isi(15, tebal: FontWeight.w700)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => onUbah(nilai + 1),
            icon: Icon(Icons.add_rounded, color: Warna.kopi, size: 18),
          ),
        ]),
      );
}
