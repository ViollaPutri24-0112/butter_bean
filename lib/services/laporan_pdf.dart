import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/format.dart';
import '../models/pesanan.dart';
import '../theme/app_theme.dart' show rupiah;
import 'data_kafe.dart';

// =====================================================================
//  LAPORAN PENJUALAN (PDF)
//  Laptop: langsung terunduh. HP: simpan / bagikan.
// =====================================================================

const _kopi = PdfColor.fromInt(0xFF5B3A29);
const _krem = PdfColor.fromInt(0xFFF8EFE7);
const _abu = PdfColor.fromInt(0xFF8A776B);
const _garis = PdfColor.fromInt(0xFFEDE3D9);

Future<void> unduhLaporan({required DateTime mulai, required DateTime akhir, required bool bulanan}) async {
  final d = DataKafe.instance;
  final namaKafe = d.pengaturan.namaKafe;
  final daftar = d.pesananAntara(mulai, akhir)..sort((a, b) => a.dibuat.compareTo(b.dibuat));
  final lunas = daftar.where((p) => p.lunas || p.status == StatusPesanan.selesai).toList();
  final pendapatan = lunas.fold(0, (a, p) => a + p.total);
  final belum = daftar.where((p) => !p.lunas && p.status != StatusPesanan.selesai).fold(0, (a, p) => a + p.total);
  final item = daftar.fold(0, (a, p) => a + p.jumlahItem);
  final diskon = daftar.fold(0, (a, p) => a + p.diskon + p.potonganPoin);
  final laris = d.terlaris(daftar).take(10).toList();
  final periode = bulanan ? bulanTahun(mulai) : tglPanjang(mulai);
  int per(String m) =>
      lunas.where((p) => MetodeBayar.kategori(p.metode) == m).fold(0, (a, p) => a + p.total);

  final huruf = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'));
  final tebal = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
  final serif = pw.Font.ttf(await rootBundle.load('assets/fonts/DMSerifDisplay-Regular.ttf'));

  final doc = pw.Document(
    title: 'Laporan $namaKafe - $periode',
    author: namaKafe,
    theme: pw.ThemeData.withFont(base: huruf, bold: tebal),
  );

  pw.Widget kotak(String label, String nilai, {bool utama = false}) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(10),
          margin: const pw.EdgeInsets.only(right: 8),
          decoration: pw.BoxDecoration(color: utama ? _kopi : _krem, borderRadius: pw.BorderRadius.circular(8)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 8.5, color: utama ? PdfColors.white : _abu)),
            pw.SizedBox(height: 3),
            pw.Text(nilai,
                style: pw.TextStyle(
                    fontSize: 13, fontWeight: pw.FontWeight.bold, color: utama ? PdfColors.white : PdfColors.black)),
          ]),
        ),
      );

  pw.Widget judul(String t) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
        child: pw.Text(t, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _kopi)),
      );

  pw.Widget tabel(List<String> kepala, List<List<String>> isi, {Set<int> kanan = const {}}) => isi.isEmpty
      ? pw.Text('Tidak ada data.', style: const pw.TextStyle(fontSize: 9, color: _abu))
      : pw.TableHelper.fromTextArray(
          headers: kepala,
          data: isi,
          border: null,
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: _kopi),
          cellStyle: const pw.TextStyle(fontSize: 8.5),
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _garis, width: 0.6))),
          oddRowDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFFCF8F4)),
          cellAlignments: {for (final k in kanan) k: pw.Alignment.centerRight},
        );

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(32, 30, 32, 30),
    footer: (ctx) => pw.Row(children: [
      pw.Text('Dibuat ${tglNota(DateTime.now())}, ${jam(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 8, color: _abu)),
      pw.Spacer(),
      pw.Text('Halaman ${ctx.pageNumber}/${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: _abu)),
    ]),
    build: (ctx) => [
      pw.Container(
        padding: const pw.EdgeInsets.all(16),
        decoration: pw.BoxDecoration(color: _kopi, borderRadius: pw.BorderRadius.circular(10)),
        child: pw.Row(children: [
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(namaKafe, style: pw.TextStyle(font: serif, fontSize: 22, color: PdfColors.white)),
              if (d.pengaturan.alamat.isNotEmpty)
                pw.Text(d.pengaturan.alamat, style: const pw.TextStyle(fontSize: 9, color: PdfColors.white)),
            ]),
          ),
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Text('LAPORAN PENJUALAN',
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
            pw.Text(periode, style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
          ]),
        ]),
      ),
      pw.SizedBox(height: 14),
      pw.Row(children: [
        kotak('Pendapatan (lunas)', rupiah(pendapatan), utama: true),
        kotak('Pesanan', '${daftar.length}'),
        kotak('Item terjual', '$item'),
        kotak('Belum dibayar', rupiah(belum)),
      ]),
      pw.SizedBox(height: 8),
      pw.Row(children: [
        for (final m in MetodeBayar.semua) kotak(m, rupiah(per(m))),
        kotak('Diskon & poin', rupiah(diskon)),
      ]),
      judul('Menu terlaris'),
      tabel(['No', 'Menu', 'Terjual'], [
        for (final (i, (nama, n)) in laris.indexed) ['${i + 1}', nama, '$n'],
      ], kanan: {2}),
      judul('Daftar pesanan'),
      tabel(['Waktu', 'Pesanan', 'Pembeli', 'Isi', 'Bayar', 'Total'], [
        for (final p in daftar)
          [
            '${tglNota(p.dibuat)} ${jam(p.dibuat)}',
            p.kode,
            p.nama,
            p.items.map((i) => '${i.jumlah}x ${i.nama}').join(', '),
            p.lunas || p.status == StatusPesanan.selesai ? 'Lunas' : 'Belum',
            rupiah(p.total),
          ],
      ], kanan: {5}),
    ],
  ));

  final bagian = bulanan
      ? '${mulai.year}-${mulai.month.toString().padLeft(2, '0')}'
      : '${mulai.year}-${mulai.month.toString().padLeft(2, '0')}-${mulai.day.toString().padLeft(2, '0')}';
  await Printing.sharePdf(bytes: await doc.save(), filename: 'Laporan-ButterBean-$bagian.pdf');
}
