import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/pesanan.dart';
import '../services/data_kafe.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/animasi.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  BAYAR ONLINE (SIMULASI)
//  QRIS, transfer bank (virtual account), atau e-wallet.
//  Tidak ada uang sungguhan: pembeli menekan "Saya sudah bayar",
//  lalu admin mengonfirmasi dan pesanan ditandai lunas.
//  Nomor rekening dibuat dengan awalan "SIM" supaya jelas palsu
//  dan tidak bisa dipakai di m-banking sungguhan.
// =====================================================================

class BayarPage extends StatefulWidget {
  final Pesanan pesanan;
  const BayarPage({super.key, required this.pesanan});

  @override
  State<BayarPage> createState() => _BayarPageState();
}

class _BayarPageState extends State<BayarPage> {
  late String _jenis; // QRIS / Transfer / E-wallet
  late int _bank;
  late int _dompet;
  bool _kirim = false;
  bool _berhasil = false;

  // Batas waktu bayar 15 menit (hitung mundur).
  late DateTime _batas = DateTime.now().add(const Duration(minutes: 15));
  Timer? _detik;

  @override
  void initState() {
    super.initState();
    _detik = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    final r = widget.pesanan.metode;
    final k = MetodeBayar.kategori(r);
    _jenis = k == MetodeBayar.tunai ? MetodeBayar.qris : k;
    _bank = MetodeBayar.bank.indexWhere(r.contains).clamp(0, MetodeBayar.bank.length - 1);
    _dompet = MetodeBayar.dompet.indexWhere(r.contains).clamp(0, MetodeBayar.dompet.length - 1);
  }

  @override
  void dispose() {
    _detik?.cancel();
    super.dispose();
  }

  String get _namaMetode => switch (_jenis) {
        MetodeBayar.transfer => 'Transfer ${MetodeBayar.bank[_bank]}',
        MetodeBayar.ewallet => MetodeBayar.dompet[_dompet],
        _ => 'QRIS',
      };

  /// Nomor virtual account / kode bayar simulasi, selalu sama untuk order yang sama.
  String _nomor(String awalan) {
    final angka = widget.pesanan.id.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) % 100000000);
    return 'SIM$awalan${angka.toString().padLeft(8, '0')}';
  }

  Future<void> _sudahBayar() async {
    setState(() => _kirim = true);
    try {
      await DataKafe.instance.klaimBayar(widget.pesanan, _namaMetode);
      if (mounted) setState(() => _berhasil = true);
    } catch (e) {
      if (mounted) {
        setState(() => _kirim = false);
        tampilkanPesan(context, 'Gagal: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.pesanan;
    final sisaWaktu = _batas.difference(DateTime.now());
    final habis = sisaWaktu.isNegative;
    final mm = habis ? '00' : sisaWaktu.inMinutes.toString().padLeft(2, '0');
    final ss = habis ? '00' : (sisaWaktu.inSeconds % 60).toString().padLeft(2, '0');

    if (_berhasil) return _Berhasil(order: o, metode: _namaMetode);

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Batas(
        lebarMaks: 560,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            // ---------- Label simulasi ----------
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Warna.kuningMuda,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                Icon(Icons.science_outlined, size: 18, color: Warna.oranye),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Mode simulasi: tidak ada uang sungguhan yang dibayar.',
                      style: Huruf.isi(12.5, tebal: FontWeight.w600, warna: Warna.teks)),
                ),
              ]),
            ),
            const SizedBox(height: 16),

            // ---------- Total ----------
            Center(child: Text('Total bayar', style: Huruf.isi(14, warna: Warna.abu))),
            Center(child: Text(rupiah(o.total), style: Huruf.judul(34, warna: Warna.kopi))),
            Center(child: Text('Pesanan ${o.kode}', style: Huruf.isi(13, warna: Warna.abu))),
            const SizedBox(height: 6),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: habis ? Warna.merahMuda : Warna.oranyeMuda,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(habis ? 'Waktu habis, buat kode baru' : 'Bayar dalam $mm:$ss',
                    style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: habis ? Warna.merah : Warna.oranye)),
              ),
            ),
            const SizedBox(height: 18),

            // ---------- Pilih cara bayar ----------
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: MetodeBayar.qris, icon: Icon(Icons.qr_code_2), label: Text('QRIS')),
                ButtonSegment(value: MetodeBayar.transfer, icon: Icon(Icons.account_balance), label: Text('Bank')),
                ButtonSegment(
                    value: MetodeBayar.ewallet, icon: Icon(Icons.account_balance_wallet_outlined), label: Text('E-wallet')),
              ],
              selected: {_jenis},
              showSelectedIcon: false,
              onSelectionChanged: (v) => setState(() => _jenis = v.first),
            ),
            const SizedBox(height: 16),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: KeyedSubtree(
                key: ValueKey('$_jenis$_bank$_dompet'),
                child: switch (_jenis) {
                  MetodeBayar.transfer => _bagianBank(),
                  MetodeBayar.ewallet => _bagianDompet(),
                  _ => _bagianQris(habis),
                },
              ),
            ),

            const SizedBox(height: 20),
            TombolUtama(
              teks: _kirim ? 'Mengirim...' : 'Saya sudah bayar',
              panah: false,
              onPressed: _kirim || habis ? null : _sudahBayar,
            ),
            if (habis)
              TextButton(
                onPressed: () => setState(() => _batas = DateTime.now().add(const Duration(minutes: 15))),
                child: Text('Buat kode baru', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.kopi)),
              ),
          ],
        ),
      ),
    );
  }

  // ---------- QRIS ----------
  Widget _bagianQris(bool habis) {
    final o = widget.pesanan;
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Warna.garis),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(18), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(children: [
          Text('QRIS', style: Huruf.judul(22, warna: const Color(0xFF14303B))),
          Text('BUTTER & BEAN · SIMULASI', style: Huruf.isi(11.5, tebal: FontWeight.w700, warna: const Color(0xFF5E7782))),
          const SizedBox(height: 10),
          Opacity(
            opacity: habis ? 0.15 : 1,
            child: QrImageView(
              data: 'BUTTERBEAN-SIMULASI|${o.kode}|${o.total}|${_batas.millisecondsSinceEpoch}',
              size: 210,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF0D2B38)),
              dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.circle, color: Color(0xFF0D2B38)),
            ),
          ),
          const SizedBox(height: 6),
          Text(rupiah(o.total), style: Huruf.isi(16, tebal: FontWeight.w700, warna: const Color(0xFF5B3A29))),
        ]),
      ),
      const SizedBox(height: 14),
      _Langkah(const [
        'Buka aplikasi bank atau e-wallet di HP-mu',
        'Pilih menu Scan / Bayar QRIS',
        'Arahkan kamera ke kode QR di atas',
        'Periksa jumlahnya, lalu tekan Bayar',
      ]),
    ]);
  }

  // ---------- Transfer bank (virtual account) ----------
  Widget _bagianBank() {
    final bank = MetodeBayar.bank[_bank];
    final va = _nomor(const {'BCA': '3901', 'BRI': '2620', 'Mandiri': '8900', 'BNI': '9880', 'BSI': '9007'}[bank]!);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _pilihan(MetodeBayar.bank, _bank, (v) => setState(() => _bank = v)),
      const SizedBox(height: 14),
      _KotakNomor(judul: 'Nomor Virtual Account $bank', nomor: va, atasNama: 'BUTTER & BEAN (simulasi)'),
      const SizedBox(height: 14),
      _Langkah([
        'Buka m-banking / ATM $bank',
        'Pilih Transfer, lalu Virtual Account',
        'Masukkan nomor virtual account di atas',
        'Pastikan jumlahnya ${rupiah(widget.pesanan.total)}, lalu kirim',
      ]),
    ]);
  }

  // ---------- E-wallet ----------
  Widget _bagianDompet() {
    final dompet = MetodeBayar.dompet[_dompet];
    final kode = _nomor('0897');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _pilihan(MetodeBayar.dompet, _dompet, (v) => setState(() => _dompet = v)),
      const SizedBox(height: 14),
      _KotakNomor(judul: 'Kode bayar $dompet', nomor: kode, atasNama: 'BUTTER & BEAN (simulasi)'),
      const SizedBox(height: 14),
      _Langkah([
        'Buka aplikasi $dompet',
        'Pilih Bayar / Transfer ke nomor tujuan',
        'Masukkan kode bayar di atas',
        'Masukkan PIN untuk menyelesaikan',
      ]),
    ]);
  }

  Widget _pilihan(List<String> daftar, int dipilih, ValueChanged<int> onPilih) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < daftar.length; i++)
            ChoiceChip(
              avatar: CircleAvatar(
                backgroundColor: i == dipilih ? Colors.white : Warna.kopiMuda,
                child: Text(daftar[i][0], style: Huruf.isi(11, tebal: FontWeight.w700, warna: Warna.kopi)),
              ),
              label: Text(daftar[i]),
              selected: i == dipilih,
              showCheckmark: false,
              onSelected: (_) => onPilih(i),
              selectedColor: Warna.kopi,
              backgroundColor: Warna.kartu,
              side: BorderSide(color: i == dipilih ? Warna.kopi : Warna.garis),
              labelStyle: Huruf.isi(13, tebal: FontWeight.w600, warna: i == dipilih ? Colors.white : Warna.teks),
            ),
        ],
      );
}

class _KotakNomor extends StatelessWidget {
  final String judul, nomor, atasNama;
  const _KotakNomor({required this.judul, required this.nomor, required this.atasNama});

  @override
  Widget build(BuildContext context) {
    final tampil = '${nomor.substring(0, 3)} ${nomor.substring(3).replaceAllMapped(RegExp(r'.{4}'), (m) => '${m[0]} ').trim()}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Warna.garis),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(judul, style: Huruf.isi(13, warna: Warna.abu)),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(
            child: Text(tampil, style: Huruf.isi(22, tebal: FontWeight.w700, warna: Warna.teks)),
          ),
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: nomor));
              tampilkanPesan(context, 'Nomor disalin');
            },
            icon: Icon(Icons.copy_rounded, size: 18, color: Warna.kopi),
            label: Text('Salin', style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.kopi)),
          ),
        ]),
        Text('a.n. $atasNama', style: Huruf.isi(12.5, warna: Warna.abu)),
      ]),
    );
  }
}

class _Langkah extends StatelessWidget {
  final List<String> langkah;
  const _Langkah(this.langkah);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, t) in langkah.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: Warna.kopiMuda,
                  child: Text('${i + 1}', style: Huruf.isi(11.5, tebal: FontWeight.w700, warna: Warna.kopi)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(t, style: Huruf.isi(13.5, tinggi: 1.4))),
              ]),
            ),
        ],
      );
}

/// Layar sukses setelah menekan "Saya sudah bayar".
class _Berhasil extends StatelessWidget {
  final Pesanan order;
  final String metode;
  const _Berhasil({required this.order, required this.metode});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Berdenyut(
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(color: Warna.kopi, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 64),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Pembayaran terkirim', style: Huruf.judul(26)),
                const SizedBox(height: 6),
                Text(
                  '${rupiah(order.total)} lewat $metode.\nKafe akan mengecek dan mengonfirmasi pembayaranmu.',
                  textAlign: TextAlign.center,
                  style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.5),
                ),
                const SizedBox(height: 24),
                TombolUtama(teks: 'Kembali', panah: false, onPressed: () => Navigator.pop(context)),
              ]),
            ),
          ),
        ),
      );
}
