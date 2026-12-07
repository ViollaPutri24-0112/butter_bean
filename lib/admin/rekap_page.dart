import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/pesanan.dart';
import '../services/data_kafe.dart';
import '../services/laporan_pdf.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  REKAP PENJUALAN (admin)
//  Hari ini / bulan ini · grafik 7 hari · menu terlaris · download PDF
// =====================================================================

class RekapPage extends StatefulWidget {
  const RekapPage({super.key});

  @override
  State<RekapPage> createState() => _RekapPageState();
}

class _RekapPageState extends State<RekapPage> {
  bool _bulanan = false;
  DateTime _tanggal = DateTime.now();
  bool _mengunduh = false;

  (DateTime, DateTime) get _rentang {
    if (_bulanan) {
      final m = DateTime(_tanggal.year, _tanggal.month);
      return (m, DateTime(m.year, m.month + 1));
    }
    final h = awalHari(_tanggal);
    return (h, h.add(const Duration(days: 1)));
  }

  void _geser(int arah) => setState(() {
        _tanggal = _bulanan
            ? DateTime(_tanggal.year, _tanggal.month + arah, 1)
            : _tanggal.add(Duration(days: arah));
      });

  Future<void> _unduh() async {
    setState(() => _mengunduh = true);
    final (mulai, akhir) = _rentang;
    try {
      await unduhLaporan(mulai: mulai, akhir: akhir, bulanan: _bulanan);
    } catch (e) {
      if (mounted) tampilkanPesan(context, 'Gagal membuat laporan: $e');
    } finally {
      if (mounted) setState(() => _mengunduh = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataKafe.instance,
      builder: (context, _) {
        final d = DataKafe.instance;
        final (mulai, akhir) = _rentang;
        final daftar = d.pesananAntara(mulai, akhir);
        final lunas = daftar.where((p) => p.lunas || p.status == StatusPesanan.selesai);
        final pendapatan = lunas.fold(0, (a, p) => a + p.total);
        final item = daftar.fold(0, (a, p) => a + p.jumlahItem);
        final rata = daftar.isEmpty ? 0 : daftar.fold(0, (a, p) => a + p.total) ~/ daftar.length;
        final laris = d.terlaris(daftar).take(5).toList();
        final nilai = daftar.where((p) => p.rating > 0).toList();
        final rataNilai = nilai.isEmpty ? 0.0 : nilai.fold(0, (a, p) => a + p.rating) / nilai.length;

        // Grafik 7 hari terakhir
        final hariIni = awalHari(DateTime.now());
        final grafik = [
          for (var i = 6; i >= 0; i--)
            () {
              final h = hariIni.subtract(Duration(days: i));
              final jml = d
                  .pesananAntara(h, h.add(const Duration(days: 1)))
                  .where((p) => p.lunas || p.status == StatusPesanan.selesai)
                  .fold(0, (a, p) => a + p.total);
              return (h, jml);
            }(),
        ];
        final tertinggi = grafik.fold(1, (a, g) => g.$2 > a ? g.$2 : a);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            Text('Rekap', style: Huruf.judul(30)),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Harian')),
                ButtonSegment(value: true, label: Text('Bulanan')),
              ],
              selected: {_bulanan},
              showSelectedIcon: false,
              onSelectionChanged: (v) => setState(() => _bulanan = v.first),
            ),
            const SizedBox(height: 8),
            Row(children: [
              IconButton(onPressed: () => _geser(-1), icon: const Icon(Icons.chevron_left)),
              Expanded(
                child: Text(_bulanan ? bulanTahun(_tanggal) : tglHari(_tanggal),
                    textAlign: TextAlign.center, style: Huruf.isi(16, tebal: FontWeight.w700)),
              ),
              IconButton(onPressed: () => _geser(1), icon: const Icon(Icons.chevron_right)),
            ]),
            const SizedBox(height: 8),

            // ---------- Pendapatan ----------
            Muncul(
              child: Container(
                padding: const EdgeInsets.all(20),
                clipBehavior: Clip.antiAlias,
                decoration: gradasiKopi(radius: 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Pendapatan (lunas)', style: Huruf.isi(13, warna: const Color(0xFFF2DCC4))),
                  AngkaNaik(pendapatan, style: Huruf.serif(36, warna: Colors.white)),
                  const SizedBox(height: 12),
                  Row(children: [
                    _Kecil('Pesanan', '${daftar.length}'),
                    _Kecil('Item', '$item'),
                    _Kecil('Rata-rata', rupiah(rata)),
                  ]),
                ]),
              ),
            ),

            // ---------- Grafik 7 hari ----------
            const SizedBox(height: 18),
            Text('7 hari terakhir', style: Huruf.isi(16, tebal: FontWeight.w700)),
            const SizedBox(height: 10),
            Container(
              height: 180,
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
              decoration: BoxDecoration(
                color: Warna.kartu,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Warna.garis),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, (h, jml)) in grafik.indexed)
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Text(jml == 0 ? '' : '${(jml / 1000).round()}rb',
                            style: Huruf.isi(9.5, warna: Warna.abu)),
                        const SizedBox(height: 4),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: jml / tertinggi),
                          duration: Duration(milliseconds: 500 + i * 80),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => Container(
                            width: 22,
                            height: 4 + 100 * v,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: i == 6 ? Warna.karamel : Warna.kopi.withAlpha(170),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][h.weekday - 1],
                            style: Huruf.isi(11, warna: Warna.abu)),
                      ]),
                    ),
                ],
              ),
            ),

            // ---------- Terlaris ----------
            const SizedBox(height: 18),
            Text('Menu terlaris', style: Huruf.isi(16, tebal: FontWeight.w700)),
            const SizedBox(height: 10),
            if (laris.isEmpty)
              const PesanKosong('Belum ada penjualan di periode ini.')
            else
              for (final (i, (nama, n)) in laris.indexed)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Warna.kartu,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Warna.garis),
                  ),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: i == 0 ? Warna.karamel : Warna.kopiMuda,
                      child: Text('${i + 1}',
                          style: Huruf.isi(13, tebal: FontWeight.w700, warna: i == 0 ? Colors.white : Warna.kopi)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(nama, style: Huruf.isi(14.5, tebal: FontWeight.w600))),
                    Text('$n terjual', style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.kopi)),
                  ]),
                ),

            if (nilai.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Warna.kuningMuda, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 30),
                  const SizedBox(width: 8),
                  Text(rataNilai.toStringAsFixed(1).replaceAll('.', ','), style: Huruf.judul(26)),
                  const SizedBox(width: 8),
                  Text('dari ${nilai.length} penilaian pembeli', style: Huruf.isi(13, warna: Warna.abu)),
                ]),
              ),
            ],

            // ---------- Download ----------
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _mengunduh ? null : _unduh,
                icon: _mengunduh
                    ? SizedBox(
                        width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Warna.kopi))
                    : Icon(Icons.download_rounded, color: Warna.kopi),
                label: Text(_bulanan ? 'Download laporan bulan ini (PDF)' : 'Download laporan hari ini (PDF)',
                    style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.kopi)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Warna.kopi, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Kecil extends StatelessWidget {
  final String label, nilai;
  const _Kecil(this.label, this.nilai);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Huruf.isi(11.5, warna: const Color(0xFFF2DCC4))),
          Text(nilai, style: Huruf.isi(15, tebal: FontWeight.w700, warna: Colors.white)),
        ]),
      );
}
