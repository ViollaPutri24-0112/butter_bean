import 'package:flutter/material.dart';

import '../models/pengaturan.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import 'pembeli_shell.dart';

// =====================================================================
//  BUTTER POINTS: poin hadiah
//  1 poin tiap belanja Rp1.000. Ditukar di halaman keranjang.
// =====================================================================

class PoinPage extends StatelessWidget {
  const PoinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final poin = AuthService.instance.akun?.poin ?? 0;
        final berikut = Pengaturan.daftarHadiah.firstWhere((h) => h.poin > poin,
            orElse: () => Pengaturan.daftarHadiah.last);
        final kurang = berikut.poin - poin;
        final kemajuan = (poin / berikut.poin).clamp(0.0, 1.0);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            Text('Butter Points', style: Huruf.judul(30)),
            const SizedBox(height: 14),

            // ---------- Kartu poin ----------
            Muncul(
              child: Container(
                height: 190,
                clipBehavior: Clip.antiAlias,
                decoration: gradasiKopi(radius: 24),
                child: Stack(children: [
                  const Positioned.fill(child: LatarBiji(jumlah: 10)),
                  Positioned(
                    right: 18,
                    top: 18,
                    child: Berdenyut(
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle),
                        child: const Icon(Icons.stars_rounded, color: Color(0xFFF2C98A), size: 40),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Poin kamu', style: Huruf.isi(13.5, warna: const Color(0xFFF2DCC4))),
                      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        AngkaNaik(poin,
                            style: Huruf.serif(48, warna: Colors.white), format: (n) => '$n'),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('poin', style: Huruf.isi(15, warna: Colors.white)),
                        ),
                      ]),
                      const Spacer(),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: kemajuan),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => LinearProgressIndicator(
                            value: v,
                            minHeight: 8,
                            backgroundColor: const Color(0x33FFFFFF),
                            color: const Color(0xFFF2C98A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kurang > 0
                            ? '$kurang poin lagi untuk ${berikut.nama}'
                            : 'Kamu bisa menukar semua hadiah! 🎉',
                        style: Huruf.isi(12.5, warna: Colors.white),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),

            // ---------- Cara dapat ----------
            const SizedBox(height: 22),
            Text('Cara mendapat poin', style: Huruf.isi(16, tebal: FontWeight.w700)),
            const SizedBox(height: 10),
            for (final (ikon, teks) in const [
              (Icons.shopping_bag_outlined, 'Belanja Rp1.000 = 1 poin'),
              (Icons.check_circle_outline, 'Poin masuk saat pesanan selesai'),
              (Icons.redeem_outlined, 'Tukar poin di halaman keranjang'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  CircleAvatar(radius: 16, backgroundColor: Warna.kopiMuda, child: Icon(ikon, size: 17, color: Warna.kopi)),
                  const SizedBox(width: 10),
                  Text(teks, style: Huruf.isi(14)),
                ]),
              ),

            // ---------- Hadiah ----------
            const SizedBox(height: 16),
            Text('Tukar hadiah', style: Huruf.isi(16, tebal: FontWeight.w700)),
            const SizedBox(height: 10),
            for (final (i, h) in Pengaturan.daftarHadiah.indexed)
              Muncul(
                urutan: i,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Warna.kartu,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: poin >= h.poin ? Warna.karamel : Warna.garis),
                  ),
                  child: Row(children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(color: Warna.karamelMuda, borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.redeem_rounded, color: Warna.karamel),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(h.nama, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                        Text('${h.poin} poin', style: Huruf.isi(12.5, warna: Warna.abu)),
                      ]),
                    ),
                    FilledButton(
                      onPressed: poin >= h.poin ? () => bukaTabPembeli(TabPembeli.menu) : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: Warna.karamel,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: Text(poin >= h.poin ? 'Pakai' : 'Kurang'),
                    ),
                  ]),
                ),
              ),
            Text('Pilih hadiahnya di keranjang saat memesan.',
                textAlign: TextAlign.center, style: Huruf.isi(12.5, warna: Warna.abu)),
          ],
        );
      },
    );
  }
}
