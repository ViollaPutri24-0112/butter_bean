import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/pesanan.dart';
import '../services/auth_service.dart';
import '../services/data_kafe.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/ui_dasar.dart';
import 'detail_pesanan_page.dart';

// =====================================================================
//  PESANAN MASUK (admin)
//  Ringkasan hari ini + daftar pesanan per status
// =====================================================================

class PesananMasukPage extends StatefulWidget {
  const PesananMasukPage({super.key});

  @override
  State<PesananMasukPage> createState() => _PesananMasukPageState();
}

class _PesananMasukPageState extends State<PesananMasukPage> {
  String _filter = 'aktif';

  static const _filterDaftar = [
    ('aktif', 'Semua aktif'),
    (StatusPesanan.baru, 'Baru'),
    (StatusPesanan.disiapkan, 'Disiapkan'),
    (StatusPesanan.siap, 'Siap'),
    (StatusPesanan.diantar, 'Diantar'),
    (StatusPesanan.selesai, 'Selesai'),
    (StatusPesanan.batal, 'Batal'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataKafe.instance,
      builder: (context, _) {
        final d = DataKafe.instance;
        final kini = DateTime.now();
        final hariIni = d.pesanan.where((p) => samaHari(p.dibuat, kini) && p.status != StatusPesanan.batal).toList();
        final pendapatan = hariIni.where((p) => p.lunas || p.status == StatusPesanan.selesai).fold(0, (a, p) => a + p.total);
        final daftar = d.pesanan.where((p) => _filter == 'aktif' ? p.aktif : p.status == _filter).toList();
        if (_filter == 'aktif') daftar.sort((a, b) => a.dibuat.compareTo(b.dibuat)); // yang lama dulu

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            Row(children: [
              const LogoKafe(ukuran: 26),
              const Spacer(),
              const TombolTema(),
            ]),
            const SizedBox(height: 10),
            Text('Halo, ${AuthService.instance.akun?.namaDepan ?? ''} 👋', style: Huruf.isi(14, warna: Warna.abu)),
            Text(tglHari(kini), style: Huruf.judul(28)),
            const SizedBox(height: 14),

            // ---------- Ringkasan hari ini ----------
            Muncul(
              child: Container(
                padding: const EdgeInsets.all(18),
                clipBehavior: Clip.antiAlias,
                decoration: gradasiKopi(radius: 24),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Pendapatan hari ini', style: Huruf.isi(13, warna: const Color(0xFFFFF3E6))),
                      AngkaNaik(pendapatan, style: Huruf.serif(30, warna: Colors.white)),
                    ]),
                  ),
                  _Angka('${hariIni.length}', 'pesanan'),
                  const SizedBox(width: 10),
                  _Angka('${d.pesanan.where((p) => p.status == StatusPesanan.baru).length}', 'baru'),
                ]),
              ),
            ),
            const SizedBox(height: 14),

            // ---------- Filter ----------
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final (kode, label) in _filterDaftar)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(kode == 'aktif' || kode == StatusPesanan.selesai || kode == StatusPesanan.batal
                            ? label
                            : '$label (${d.pesanan.where((p) => p.status == kode).length})'),
                        selected: _filter == kode,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = kode),
                        selectedColor: Warna.kopi,
                        backgroundColor: Warna.kartu,
                        shape: const StadiumBorder(),
                        side: BorderSide(color: _filter == kode ? Warna.kopi : Warna.garis),
                        labelStyle: Huruf.isi(13,
                            tebal: FontWeight.w600, warna: _filter == kode ? Colors.white : Warna.teks),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (!d.siap)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator(color: Warna.kopi)),
              )
            else if (daftar.isEmpty)
              const PesanKosong('Belum ada pesanan di sini.', ikon: Icons.coffee_outlined)
            else
              for (final (i, p) in daftar.indexed) Muncul(urutan: i < 6 ? i : 6, child: KartuPesananAdmin(p)),
          ],
        );
      },
    );
  }
}

class _Angka extends StatelessWidget {
  final String nilai, label;
  const _Angka(this.nilai, this.label);

  @override
  Widget build(BuildContext context) => Container(
        width: 66,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0x26FFFFFF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(children: [
          Text(nilai, style: Huruf.judul(22, warna: Colors.white)),
          Text(label, style: Huruf.isi(11, warna: const Color(0xFFFFF3E6))),
        ]),
      );
}

class KartuPesananAdmin extends StatelessWidget {
  final Pesanan p;
  const KartuPesananAdmin(this.p, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => DetailPesananPage(id: p.id))),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: bayangLembut,
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(width: 5, color: Warna.status(p.status)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        GambarMenu(p.items.isEmpty ? '' : p.items.first.gambar,
                            foto: p.items.isEmpty ? '' : p.items.first.foto, ukuran: 52, radius: 14),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Text(p.kode, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                              const SizedBox(width: 6),
                              Icon(p.antar ? Icons.delivery_dining_rounded : Icons.storefront_rounded,
                                  size: 16, color: Warna.abu),
                              const Spacer(),
                              Text(jam(p.dibuat), style: Huruf.isi(12, warna: Warna.abu)),
                            ]),
                            Text(p.nama, style: Huruf.isi(13.5, tebal: FontWeight.w600)),
                            Text(p.items.map((i) => '${i.jumlah}x ${i.nama}').join(', '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Huruf.isi(12, warna: Warna.abu)),
                            const SizedBox(height: 6),
                            Row(children: [
                              _Lencana(p.labelStatus, Warna.status(p.status), Warna.statusMuda(p.status)),
                              const SizedBox(width: 6),
                              if (p.menungguKonfirmasi)
                                _Lencana('💳 Cek bayar', Colors.white, Warna.karamel)
                              else
                                _Lencana(p.lunas ? 'Lunas' : 'Belum bayar', p.lunas ? Warna.sukses : Warna.abu,
                                    p.lunas ? Warna.suksesMuda : Warna.abuMuda),
                              const Spacer(),
                              Text(rupiah(p.total), style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.kopi)),
                            ]),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

class _Lencana extends StatelessWidget {
  final String teks;
  final Color warna, latar;
  const _Lencana(this.teks, this.warna, this.latar);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(7)),
        child: Text(teks, style: Huruf.isi(11, tebal: FontWeight.w700, warna: warna)),
      );
}
