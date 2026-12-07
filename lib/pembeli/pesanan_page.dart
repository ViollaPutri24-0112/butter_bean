import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/pesanan.dart';
import '../services/data_kafe.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/ilustrasi_menu.dart';
import 'lacak_page.dart';
import 'pembeli_shell.dart';

// =====================================================================
//  PESANAN SAYA: berjalan & riwayat
// =====================================================================

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});

  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  bool _riwayat = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataKafe.instance,
      builder: (context, _) {
        final semua = DataKafe.instance.pesanan;
        final daftar = semua.where((p) => _riwayat ? !p.aktif : p.aktif).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            Text('Pesanan saya', style: Huruf.judul(30)),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text('Berjalan (${semua.where((p) => p.aktif).length})')),
                const ButtonSegment(value: true, label: Text('Riwayat')),
              ],
              selected: {_riwayat},
              showSelectedIcon: false,
              onSelectionChanged: (v) => setState(() => _riwayat = v.first),
            ),
            const SizedBox(height: 16),
            if (daftar.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Column(children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(color: Warna.kopiMuda, shape: BoxShape.circle),
                    child: Icon(Icons.receipt_long_outlined, size: 46, color: Warna.kopi),
                  ),
                  const SizedBox(height: 12),
                  Text(_riwayat ? 'Belum ada riwayat' : 'Belum ada pesanan berjalan', style: Huruf.judul(18)),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () => bukaTabPembeli(TabPembeli.menu),
                    style: FilledButton.styleFrom(backgroundColor: Warna.kopi, shape: const StadiumBorder()),
                    child: const Text('Pesan sekarang'),
                  ),
                ]),
              ),
            for (final (i, p) in daftar.indexed) Muncul(urutan: i < 6 ? i : 6, child: _KartuPesanan(p)),
          ],
        );
      },
    );
  }
}

class _KartuPesanan extends StatelessWidget {
  final Pesanan p;
  const _KartuPesanan(this.p);

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => bukaLacak(context, p.id),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: bayangLembut,
              ),
              child: Row(children: [
                GambarMenu(p.items.isEmpty ? '' : p.items.first.gambar,
                    foto: p.items.isEmpty ? '' : p.items.first.foto, ukuran: 64, radius: 16),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(p.kode, style: Huruf.isi(14.5, tebal: FontWeight.w700))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Warna.statusMuda(p.status),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(p.labelStatus,
                            style: Huruf.isi(11, tebal: FontWeight.w700, warna: Warna.status(p.status))),
                      ),
                    ]),
                    const SizedBox(height: 3),
                    Text(
                      p.items.map((i) => '${i.jumlah}x ${i.nama}').join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Huruf.isi(12.5, warna: Warna.abu),
                    ),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text(rupiah(p.total), style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.kopi)),
                      const Spacer(),
                      Text(tglRelatif(p.dibuat), style: Huruf.isi(11.5, warna: Warna.samar)),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}
