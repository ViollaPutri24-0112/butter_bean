import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/foto_bawaan.dart';
import '../models/menu.dart';
import '../models/pengaturan.dart';
import '../models/pesanan.dart';
import '../services/auth_service.dart';
import '../services/data_kafe.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/info_tutup.dart';
import '../widgets/kartu_menu.dart';
import '../widgets/ulasan.dart';
import '../widgets/voucher.dart';
import 'kabar_sheet.dart';
import 'keranjang_page.dart';
import 'lacak_page.dart';
import 'pembeli_shell.dart';

// =====================================================================
//  BERANDA PEMBELI
//  Sapaan · cari · promo · populer · poin · kategori · voucher
// =====================================================================

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  static const _ikonKategori = {
    Kategori.kopi: Gambar.kopiPanas,
    Kategori.nonKopi: Gambar.matcha,
    Kategori.roti: Gambar.croissant,
    Kategori.kue: Gambar.kue,
    Kategori.camilan: Gambar.donat,
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([DataKafe.instance, AuthService.instance]),
      builder: (context, _) {
        final d = DataKafe.instance;
        final a = AuthService.instance.akun;
        if (a == null) return const SizedBox();
        final populer = d.menu.where((m) => m.populer && m.tersedia).toList();
        final aktif = d.pesanan.where((p) => p.aktif).toList();
        final promoTerbaik = d.pengaturan.daftarPromo.isEmpty
            ? null
            : d.pengaturan.daftarPromo.reduce((x, y) => x.persen >= y.persen ? x : y);

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                // ---------- Sapaan ----------
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
                  child: Row(children: [
                    Expanded(
                      child: Muncul(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${sapaanWaktu()}, ${a.namaDepan} ☕',
                              style: Huruf.isi(14, warna: Warna.abu)),
                          const SizedBox(height: 2),
                          Text('Mau ngopi apa\nhari ini?', style: Huruf.judul(30)),
                        ]),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Pemberitahuan',
                      onPressed: () => bukaKabar(context),
                      icon: Badge(
                        isLabelVisible: d.belumDibaca > 0,
                        label: Text('${d.belumDibaca}'),
                        backgroundColor: Warna.karamel,
                        child: Icon(Icons.notifications_none_rounded, color: Warna.teks),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => bukaTabPembeli(TabPembeli.akun),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Warna.kopi,
                        child: Text(a.inisial, style: Huruf.isi(16, tebal: FontWeight.w700, warna: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ]),
                ),

                // ---------- Cari ----------
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(children: [
                    Expanded(
                      child: TextField(
                        textInputAction: TextInputAction.search,
                        onSubmitted: (v) => bukaTabPembeli(TabPembeli.menu, cari: v.trim()),
                        decoration: InputDecoration(
                          hintText: 'Cari kopi, roti, kue...',
                          prefixIcon: Icon(Icons.search_rounded, color: Warna.abu),
                          filled: true,
                          fillColor: Warna.kartu,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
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
                    const SizedBox(width: 10),
                    Material(
                      color: Warna.kopi,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => bukaTabPembeli(TabPembeli.menu),
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(Icons.tune_rounded, color: Colors.white),
                        ),
                      ),
                    ),
                  ]),
                ),

                // ---------- Kafe tutup? ----------
                const InfoTutup(padding: EdgeInsets.fromLTRB(20, 16, 20, 0)),

                // ---------- Pesanan aktif ----------
                for (final p in aktif.take(2))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _KartuAktif(p),
                  ),

                // ---------- Banner promo ----------
                if (promoTerbaik != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Muncul(urutan: 1, child: _BannerPromo(promoTerbaik)),
                  ),

                // ---------- Populer ----------
                _Judul('Populer sekarang', aksi: 'Lihat semua', onAksi: () => bukaTabPembeli(TabPembeli.menu)),
                SizedBox(
                  height: 306,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                    itemCount: populer.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => Muncul(urutan: i, child: KartuMenuPopuler(populer[i])),
                  ),
                ),

                // ---------- Kata pembeli (ulasan terbaru) ----------
                const KataPembeli(),

                // ---------- Poin ----------
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: _KartuPoin(poin: a.poin),
                ),

                // ---------- Kategori ----------
                _Judul('Kategori', aksi: 'Semua', onAksi: () => bukaTabPembeli(TabPembeli.menu, kategori: '')),
                SizedBox(
                  height: 96,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      for (final (i, k) in Kategori.semua.indexed)
                        Muncul(
                          urutan: i,
                          child: GestureDetector(
                            onTap: () => bukaTabPembeli(TabPembeli.menu, kategori: k),
                            child: SizedBox(
                              width: 76,
                              child: Column(children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Warna.pastel[i % Warna.pastel.length],
                                  ),
                                  child: ClipOval(child: GambarMenu(_ikonKategori[k]!, ukuran: 56, radius: 28)),
                                ),
                                const SizedBox(height: 6),
                                Text(k, style: Huruf.isi(12, tebal: FontWeight.w600)),
                              ]),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // ---------- Voucher ----------
                if (d.pengaturan.daftarPromo.isNotEmpty) ...[
                  const _Judul('Voucher untukmu 🎟️'),
                  SizedBox(
                    height: 108,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        for (final v in d.pengaturan.daftarPromo)
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: KartuVoucher(
                              promo: v,
                              onPakai: () {
                                voucherDipilih.value = v.kode;
                                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KeranjangPage()));
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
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

class _Judul extends StatelessWidget {
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;
  const _Judul(this.teks, {this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 10, 10),
        child: Row(children: [
          Expanded(child: Text(teks, style: Huruf.judul(20))),
          if (aksi != null)
            TextButton(
              onPressed: onAksi,
              child: Text(aksi!, style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
            ),
        ]),
      );
}

/// Banner promo cokelat dengan cangkir beruap.
class _BannerPromo extends StatefulWidget {
  final Promo promo;
  const _BannerPromo(this.promo);

  @override
  State<_BannerPromo> createState() => _BannerPromoState();
}

class _BannerPromoState extends State<_BannerPromo> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.promo;
    return Container(
      height: 180,
      clipBehavior: Clip.antiAlias,
      decoration: gradasiKopi(radius: 24),
      child: Stack(children: [
        const Positioned.fill(child: LatarBiji(jumlah: 8)),
        Positioned(
          right: -10,
          bottom: -6,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, math.sin(_c.value * math.pi * 2) * 3),
              child: child,
            ),
            child: Container(
              width: 140,
              height: 140,
              margin: const EdgeInsets.only(right: 18, bottom: 26),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xCCFFFFFF), width: 5),
                boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 18, offset: Offset(0, 8))],
              ),
              child: ClipOval(
                child: FotoMenu(
                  fotoPromo,
                  cadangan: CustomPaint(painter: LukisMenu(Gambar.kopiPanas, 0, uap: _c)),
                ),
              ),
            ),
          ),
        ),
        Padding(
          // Kanan diberi ruang untuk cangkir; isi teks mengecil sendiri
          // kalau layarnya sempit supaya tidak keluar garis kuning-hitam.
          padding: const EdgeInsets.fromLTRB(20, 16, 150, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('PROMO SPESIAL',
                    style: Huruf.isi(10.5, tebal: FontWeight.w700, warna: Colors.white).copyWith(letterSpacing: 1)),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text('Diskon ${p.persen}%', maxLines: 1, style: Huruf.serif(30, warna: Colors.white)),
              ),
              Text(
                p.minimal > 0 ? 'Min. belanja ${rupiah(p.minimal)}' : 'Untuk semua menu',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Huruf.isi(12.5, warna: const Color(0xFFFFF3E6)),
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Berdenyut(
                child: FilledButton(
                  onPressed: () {
                    voucherDipilih.value = p.kode;
                    bukaTabPembeli(TabPembeli.menu);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFD65F1C),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: Size.zero,
                    shape: const StadiumBorder(),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Pesan sekarang',
                        style: Huruf.isi(13, tebal: FontWeight.w700, warna: const Color(0xFFD65F1C))),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_rounded, size: 16),
                  ]),
                ),
              ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _KartuPoin extends StatelessWidget {
  final int poin;
  const _KartuPoin({required this.poin});

  @override
  Widget build(BuildContext context) {
    final berikut = Pengaturan.daftarHadiah.firstWhere((h) => h.poin > poin,
        orElse: () => Pengaturan.daftarHadiah.last);
    return Material(
      color: Warna.karamelMuda,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => bukaTabPembeli(TabPembeli.poin),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: Warna.karamel, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.stars_rounded, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Butter Points', style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                Text(
                  poin >= berikut.poin ? 'Kamu bisa tukar hadiah!' : 'Kamu punya $poin poin',
                  style: Huruf.isi(12.5, warna: Warna.abu),
                ),
              ]),
            ),
            FilledButton(
              onPressed: () => bukaTabPembeli(TabPembeli.poin),
              style: FilledButton.styleFrom(
                backgroundColor: Warna.kopi,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Text('Lihat hadiah'),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Kartu pesanan yang sedang berjalan.
class _KartuAktif extends StatelessWidget {
  final Pesanan p;
  const _KartuAktif(this.p);

  @override
  Widget build(BuildContext context) => Material(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => bukaLacak(context, p.id),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Warna.status(p.status).withAlpha(120), width: 1.5),
            ),
            child: Row(children: [
              Berdenyut(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Warna.statusMuda(p.status), shape: BoxShape.circle),
                  child: Icon(p.antar ? Icons.delivery_dining_rounded : Icons.coffee_maker_rounded,
                      color: Warna.status(p.status)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.labelStatus, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                  Text('${p.kode} · ${p.jumlahItem} item · ${rupiah(p.total)}',
                      style: Huruf.isi(12.5, warna: Warna.abu)),
                ]),
              ),
              Text('Lacak', style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
              Icon(Icons.chevron_right_rounded, color: Warna.karamel),
            ]),
          ),
        ),
      );
}
