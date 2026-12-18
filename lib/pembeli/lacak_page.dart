import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/menu.dart';
import '../models/pesanan.dart';
import '../services/data_kafe.dart';
import '../services/keranjang.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/animasi.dart';
import '../widgets/peta_asli.dart';
import '../widgets/ulasan.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/ui_dasar.dart';
import 'bayar_page.dart';

// =====================================================================
//  LACAK PESANAN
//  Perkiraan waktu · animasi · tahapan · rincian · bayar · nilai
// =====================================================================

void bukaLacak(BuildContext context, String id) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LacakPage(id: id)));

class LacakPage extends StatelessWidget {
  final String id;

  /// true = baru saja memesan (tampil ucapan terima kasih).
  final bool baru;
  const LacakPage({super.key, required this.id, this.baru = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lacak pesanan')),
      body: ListenableBuilder(
        listenable: DataKafe.instance,
        builder: (context, _) {
          final d = DataKafe.instance;
          final cari = d.pesanan.where((p) => p.id == id);
          if (cari.isEmpty) {
            return Center(child: CircularProgressIndicator(color: Warna.kopi));
          }
          final p = cari.first;
          final tahap = p.antar
              ? [
                  (StatusPesanan.baru, 'Diterima'),
                  (StatusPesanan.disiapkan, 'Disiapkan'),
                  (StatusPesanan.diantar, 'Diantar'),
                  (StatusPesanan.selesai, 'Tiba'),
                ]
              : [
                  (StatusPesanan.baru, 'Diterima'),
                  (StatusPesanan.disiapkan, 'Disiapkan'),
                  (StatusPesanan.siap, 'Siap'),
                  (StatusPesanan.selesai, 'Diambil'),
                ];
          final urutan = [
            StatusPesanan.baru,
            StatusPesanan.disiapkan,
            StatusPesanan.siap,
            StatusPesanan.diantar,
            StatusPesanan.selesai,
          ];
          final posisiStatus = urutan.indexOf(p.status);
          var posisi = -1;
          for (var i = 0; i < tahap.length; i++) {
            if (urutan.indexOf(tahap[i].$1) <= posisiStatus) posisi = i;
          }
          final bisaBayarOnline = !p.lunas &&
              p.status != StatusPesanan.batal &&
              MetodeBayar.kategori(p.metode) != MetodeBayar.tunai;

          return Batas(
            lebarMaks: 620,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
              children: [
                if (baru)
                  Muncul(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Warna.suksesMuda,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(children: [
                        Icon(Icons.check_circle_rounded, color: Warna.sukses),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('Terima kasih! Pesananmu sudah kami terima.',
                              style: Huruf.isi(14, tebal: FontWeight.w600)),
                        ),
                      ]),
                    ),
                  ),

                // ---------- Waktu & animasi ----------
                Muncul(
                  urutan: 1,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
                    decoration: BoxDecoration(
                      color: Warna.kartu,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: bayangLembut,
                    ),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Pesanan ${p.kode}', style: Huruf.isi(13, warna: Warna.abu)),
                          const SizedBox(height: 6),
                          Text(
                            p.status == StatusPesanan.batal
                                ? 'Dibatalkan'
                                : p.status == StatusPesanan.selesai
                                    ? 'Selesai ✨'
                                    : p.perkiraanMenit == 0
                                        ? 'Siap diambil!'
                                        : '${math.max(1, p.perkiraanMenit - 5)}–${p.perkiraanMenit} menit',
                            style: Huruf.judul(28),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p.status == StatusPesanan.selesai || p.status == StatusPesanan.batal
                                ? tglPendek(p.dibuat)
                                : p.antar
                                    ? 'Perkiraan tiba di rumahmu'
                                    : 'Perkiraan siap diambil di kafe',
                            style: Huruf.isi(13, warna: Warna.abu),
                          ),
                        ]),
                      ),
                      SizedBox(
                        width: 120,
                        height: 110,
                        child: p.status == StatusPesanan.diantar || (p.antar && p.status == StatusPesanan.siap)
                            ? const _MotorAntar()
                            : GambarMenu(
                                p.items.isEmpty ? Gambar.kopiPanas : p.items.first.gambar,
                                foto: p.items.isEmpty ? '' : p.items.first.foto,
                                ukuran: 110,
                                radius: 24,
                                hidup: true,
                              ),
                      ),
                    ]),
                  ),
                ),

                // ---------- Tahapan ----------
                if (p.status != StatusPesanan.batal) ...[
                  const SizedBox(height: 18),
                  Muncul(urutan: 2, child: _Tahapan(tahap: [for (final t in tahap) t.$2], posisi: posisi)),
                ],

                // ---------- Peta asli pengantaran ----------
                if (p.antar && (p.status == StatusPesanan.siap || p.status == StatusPesanan.diantar)) ...[
                  const SizedBox(height: 18),
                  Muncul(
                    urutan: 3,
                    child: PetaAsli(
                      p: p,
                      label: p.status == StatusPesanan.diantar ? 'Kurir menuju rumahmu' : 'Siap diantar dari kafe',
                    ),
                  ),
                ],

                // ---------- Kurir pengantar ----------
                if (p.antar && p.adaKurir && p.status != StatusPesanan.batal) ...[
                  const SizedBox(height: 18),
                  Muncul(
                    urutan: 3,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Warna.kartu,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: bayangLembut,
                      ),
                      child: Row(children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Warna.karamelMuda,
                          child: Icon(Icons.delivery_dining_rounded, color: Warna.karamel, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(p.kurirNama, style: Huruf.isi(15, tebal: FontWeight.w700)),
                            Text(
                              p.status == StatusPesanan.selesai
                                  ? 'Sudah mengantar pesananmu'
                                  : p.status == StatusPesanan.diantar
                                      ? 'Sedang menuju rumahmu'
                                      : 'Kurirmu, menunggu pesanan siap',
                              style: Huruf.isi(12.5, warna: Warna.abu),
                            ),
                          ]),
                        ),
                        if (p.kurirWa.isNotEmpty && p.aktif)
                          IconButton.filledTonal(
                            tooltip: 'Chat kurir',
                            onPressed: () => kirimWa(p.kurirWa, 'Halo ${p.kurirNama}, saya ${p.nama} soal pesanan ${p.kode}.'),
                            icon: const Icon(Icons.chat_rounded),
                          ),
                      ]),
                    ),
                  ),
                ],

                // ---------- Bayar online ----------
                if (bisaBayarOnline) ...[
                  const SizedBox(height: 18),
                  p.menungguKonfirmasi
                      ? Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Warna.kuningMuda,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(children: [
                            Icon(Icons.hourglass_top_rounded, color: Warna.karamel),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text('Pembayaran ${rupiah(p.klaimJumlah)} sedang dicek kafe',
                                  style: Huruf.isi(14, tebal: FontWeight.w600)),
                            ),
                          ]),
                        )
                      : SizedBox(
                          height: 54,
                          child: FilledButton.icon(
                            onPressed: () => Navigator.of(context)
                                .push(MaterialPageRoute(builder: (_) => BayarPage(pesanan: p))),
                            icon: const Icon(Icons.qr_code_2_rounded),
                            label: Text('Bayar sekarang · ${rupiah(p.total)}',
                                style: Huruf.isi(15.5, tebal: FontWeight.w700, warna: Colors.white)),
                            style: FilledButton.styleFrom(
                              backgroundColor: Warna.karamel,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),
                ],

                // ---------- Rincian ----------
                const SizedBox(height: 18),
                Text('Rincian pesanan', style: Huruf.isi(16, tebal: FontWeight.w700)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Warna.kartu,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: bayangLembut,
                  ),
                  child: Column(children: [
                    for (final i in p.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(children: [
                          GambarMenu(i.gambar, foto: i.foto, ukuran: 44, radius: 12),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${i.jumlah}x ${i.nama}', style: Huruf.isi(14, tebal: FontWeight.w600)),
                              if (i.pilihan.isNotEmpty)
                                Text(i.pilihan, style: Huruf.isi(11.5, warna: Warna.abu)),
                            ]),
                          ),
                          Text(rupiah(i.subtotal), style: Huruf.isi(14, tebal: FontWeight.w600)),
                        ]),
                      ),
                    Divider(color: Warna.garis),
                    if (p.diskon > 0) _baris('Voucher ${p.promoKode}', '-${rupiah(p.diskon)}'),
                    if (p.potonganPoin > 0) _baris('Tukar ${p.poinDipakai} poin', '-${rupiah(p.potonganPoin)}'),
                    if (p.ongkir > 0) _baris('Ongkir', rupiah(p.ongkir)),
                    _baris('Total', rupiah(p.total), tebal: true),
                    _baris('Pembayaran', p.lunas ? '${p.metode} · LUNAS ✓' : p.metode),
                    _baris('Cara ambil', p.antar ? 'Diantar' : 'Ambil sendiri'),
                    if (p.antar) _baris('Alamat', p.alamat),
                  ]),
                ),

                // ---------- Nilai ----------
                if (p.status == StatusPesanan.selesai) ...[
                  const SizedBox(height: 18),
                  _Nilai(p),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      for (final i in p.items) {
                        Keranjang.instance.tambah(i);
                      }
                      tampilkanPesan(context, 'Pesanan dimasukkan lagi ke keranjang 🧺');
                    },
                    icon: Icon(Icons.replay_rounded, color: Warna.kopi),
                    label: Text('Pesan lagi', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.kopi)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: Warna.kopi),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ],

                // ---------- Bantuan & batal ----------
                if (d.pengaturan.waUsaha.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Kartu(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(14),
                    onTap: () => kirimWa(d.pengaturan.waUsaha,
                        'Halo ${d.pengaturan.namaKafe}, saya mau tanya pesanan ${p.kode}.'),
                    child: Row(children: [
                      CircleAvatar(
                        backgroundColor: Warna.kopiMuda,
                        child: Icon(Icons.support_agent_rounded, color: Warna.kopi),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Butuh bantuan?', style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                          Text('Chat kafe lewat WhatsApp', style: Huruf.isi(12.5, warna: Warna.abu)),
                        ]),
                      ),
                      Icon(Icons.chevron_right_rounded, color: Warna.abu),
                    ]),
                  ),
                ],
                if (p.status == StatusPesanan.baru) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () async {
                      if (!await konfirmasi(context, 'Batalkan pesanan?', 'Pesanan ${p.kode} akan dibatalkan.',
                          ya: 'Batalkan')) {
                        return;
                      }
                      try {
                        await d.batalkan(p);
                      } catch (e) {
                        if (context.mounted) tampilkanPesan(context, 'Gagal: $e');
                      }
                    },
                    icon: Icon(Icons.close_rounded, color: Warna.merah),
                    label: Text('Batalkan pesanan',
                        style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.merah)),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _baris(String kiri, String kanan, {bool tebal = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(kiri, style: Huruf.isi(13.5, warna: Warna.abu))),
          const SizedBox(width: 10),
          Flexible(
            child: Text(kanan,
                textAlign: TextAlign.right,
                style: Huruf.isi(tebal ? 16.5 : 13.5,
                    tebal: tebal ? FontWeight.w700 : FontWeight.w600, warna: tebal ? Warna.kopi : Warna.teks)),
          ),
        ]),
      );
}

/// Tahapan mendatar: titik bulat bertanda centang + garis.
class _Tahapan extends StatelessWidget {
  final List<String> tahap;
  final int posisi;
  const _Tahapan({required this.tahap, required this.posisi});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < tahap.length; i++)
            Expanded(
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == 0 ? Colors.transparent : (i <= posisi ? Warna.kopi : Warna.garis),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < posisi ? Warna.kopi : (i == posisi ? Warna.karamel : Warna.kartu),
                      border: Border.all(color: i <= posisi ? Colors.transparent : Warna.garis, width: 2),
                      boxShadow: i == posisi
                          ? [BoxShadow(color: Warna.karamel.withAlpha(110), blurRadius: 12)]
                          : const [],
                    ),
                    child: i <= posisi
                        ? Icon(i < posisi ? Icons.check_rounded : Icons.more_horiz_rounded,
                            size: 17, color: Colors.white)
                        : null,
                  ),
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == tahap.length - 1 ? Colors.transparent : (i < posisi ? Warna.kopi : Warna.garis),
                    ),
                  ),
                ]),
                const SizedBox(height: 6),
                Text(tahap[i],
                    style: Huruf.isi(12,
                        tebal: i == posisi ? FontWeight.w700 : FontWeight.w500,
                        warna: i <= posisi ? Warna.teks : Warna.abu)),
              ]),
            ),
        ],
      );
}

/// Motor kurir bergerak di jalan (animasi sederhana).
class _MotorAntar extends StatefulWidget {
  const _MotorAntar();

  @override
  State<_MotorAntar> createState() => _MotorAntarState();
}

class _MotorAntarState extends State<_MotorAntar> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(alignment: Alignment.center, children: [
          // garis jalan bergerak
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: CustomPaint(size: const Size(120, 4), painter: _Jalan(_c.value, Warna.garis)),
          ),
          Transform.translate(
            offset: Offset(0, math.sin(_c.value * math.pi * 2) * 1.5),
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(color: Warna.karamelMuda, shape: BoxShape.circle),
              child: Icon(Icons.delivery_dining_rounded, size: 46, color: Warna.karamel),
            ),
          ),
        ]),
      );
}

class _Jalan extends CustomPainter {
  final double t;
  final Color warna;
  _Jalan(this.t, this.warna);

  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = warna
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var x = -20.0 + (1 - t) * 20; x < s.width; x += 20) {
      c.drawLine(Offset(x, 2), Offset(x + 10, 2), p);
    }
  }

  @override
  bool shouldRepaint(_Jalan old) => old.t != t;
}

/// Ulasan setelah pesanan selesai (bintang + komentar per menu).
class _Nilai extends StatelessWidget {
  final Pesanan p;
  const _Nilai(this.p);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: DataKafe.instance,
        builder: (context, _) {
          final sudah = DataKafe.instance.sudahDiulas(p);
          final punyaku = DataKafe.instance.ulasan.where((u) => u.pesananId == p.id).toList();
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Warna.kuningMuda, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.rate_review_rounded, color: Color(0xFFFFB300)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(sudah ? 'Terima kasih atas ulasanmu!' : 'Bagaimana rasanya?',
                      style: Huruf.isi(15, tebal: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 8),
              if (sudah)
                for (final u in punyaku)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(u.menuNama, style: Huruf.isi(13.5, tebal: FontWeight.w600))),
                        BarisBintang(u.bintang, ukuran: 15),
                      ]),
                      if (u.komentar.isNotEmpty)
                        Text('"${u.komentar}"', style: Huruf.isi(12.5, warna: Warna.abu, tinggi: 1.4)),
                    ]),
                  )
              else ...[
                Text('Beri bintang & komentar untuk tiap menu, seperti di Shopee.',
                    style: Huruf.isi(13, warna: Warna.abu)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () => bukaFormUlasan(context, p),
                    icon: const Icon(Icons.star_rounded),
                    label: Text('Beri ulasan', style: Huruf.isi(15, tebal: FontWeight.w700, warna: Colors.white)),
                    style: FilledButton.styleFrom(backgroundColor: Warna.karamel, shape: const StadiumBorder()),
                  ),
                ),
              ],
            ]),
          );
        },
      );
}
