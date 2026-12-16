import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/akun.dart';
import '../models/pesanan.dart';
import '../services/auth_service.dart';
import '../services/data_kafe.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  DETAIL PESANAN (admin)
//  Ubah status · konfirmasi bayar · hubungi pembeli · pilih kurir
// =====================================================================

class DetailPesananPage extends StatelessWidget {
  final String id;
  const DetailPesananPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataKafe.instance,
      builder: (context, _) {
        final d = DataKafe.instance;
        final cari = d.pesanan.where((p) => p.id == id);
        if (cari.isEmpty) {
          return Scaffold(appBar: AppBar(), body: const PesanKosong('Pesanan tidak ditemukan.'));
        }
        final p = cari.first;

        // Langkah berikutnya sesuai status sekarang.
        final (String, String, IconData)? lanjut = switch (p.status) {
          StatusPesanan.baru => (StatusPesanan.disiapkan, 'Terima & siapkan', Icons.coffee_maker_rounded),
          StatusPesanan.disiapkan =>
            (StatusPesanan.siap, p.antar ? 'Siap diantar' : 'Siap diambil', Icons.check_circle_outline_rounded),
          StatusPesanan.siap => p.antar
              ? (StatusPesanan.diantar, 'Mulai antar', Icons.delivery_dining_rounded)
              : (StatusPesanan.selesai, 'Sudah diambil', Icons.done_all_rounded),
          StatusPesanan.diantar => (StatusPesanan.selesai, 'Sudah sampai', Icons.done_all_rounded),
          _ => null,
        };

        return Scaffold(
          appBar: AppBar(
            title: Text('Pesanan ${p.kode}'),
            actions: [
              if (p.wa.isNotEmpty)
                IconButton(
                  tooltip: 'Kirim ringkasan lewat WhatsApp',
                  onPressed: () => kirimWa(p.wa, teksPesanan(p, d.pengaturan.namaKafe)),
                  icon: Icon(Icons.chat_outlined, color: Warna.kopi),
                ),
            ],
          ),
          body: Batas(
            lebarMaks: 640,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
              children: [
                // ---------- Klaim bayar ----------
                if (p.menungguKonfirmasi) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Warna.kuningMuda,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Warna.karamel.withAlpha(120)),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Icon(Icons.payments_rounded, color: Warna.karamel),
                        const SizedBox(width: 8),
                        Text('Pembeli sudah bayar', style: Huruf.isi(15.5, tebal: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 4),
                      Text('${rupiah(p.klaimJumlah)} lewat ${p.klaimMetode} (simulasi).',
                          style: Huruf.isi(13.5, warna: Warna.abu)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => d.tolakKlaim(p),
                            style: OutlinedButton.styleFrom(side: BorderSide(color: Warna.merah)),
                            child: Text('Tolak', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.merah)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: () {
                              d.tandaiLunas(p, true);
                              tampilkanPesan(context, 'Pembayaran dikonfirmasi ✓');
                            },
                            style: FilledButton.styleFrom(backgroundColor: Warna.sukses),
                            child: const Text('Konfirmasi lunas'),
                          ),
                        ),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 14),
                ],

                // ---------- Status ----------
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Warna.statusMuda(p.status),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(children: [
                    Icon(Icons.circle, size: 12, color: Warna.status(p.status)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(p.labelStatus, style: Huruf.isi(16, tebal: FontWeight.w700))),
                    Text(tglPendek(p.dibuat), style: Huruf.isi(12, warna: Warna.abu)),
                  ]),
                ),
                if (lanjut != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: () => d.ubahStatus(p, lanjut.$1),
                      icon: Icon(lanjut.$3),
                      label: Text(lanjut.$2, style: Huruf.isi(16, tebal: FontWeight.w700, warna: Colors.white)),
                      style: FilledButton.styleFrom(
                        backgroundColor: Warna.kopi,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],

                // ---------- Pembeli ----------
                const SizedBox(height: 18),
                _Kotak(children: [
                  Row(children: [
                    CircleAvatar(
                      backgroundColor: Warna.kopi,
                      child: Text(p.nama.isEmpty ? '?' : p.nama[0].toUpperCase(),
                          style: Huruf.isi(16, tebal: FontWeight.w700, warna: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.nama, style: Huruf.isi(15, tebal: FontWeight.w700)),
                        Text(p.wa.isEmpty ? 'WhatsApp belum diisi' : p.wa,
                            style: Huruf.isi(12.5, warna: Warna.abu)),
                      ]),
                    ),
                    if (p.wa.isNotEmpty)
                      IconButton.filledTonal(
                        onPressed: () => kirimWa(p.wa, 'Halo ${p.nama}, ini dari ${d.pengaturan.namaKafe} soal pesanan ${p.kode}.'),
                        icon: const Icon(Icons.chat_rounded),
                      ),
                  ]),
                  const SizedBox(height: 10),
                  _Baris(p.antar ? 'Diantar ke' : 'Cara ambil', p.antar ? p.alamat : 'Ambil sendiri di kafe'),
                  if (p.catatan.isNotEmpty) _Baris('Catatan', p.catatan),
                ]),

                // ---------- Kurir (khusus pesanan antar) ----------
                if (p.antar) ...[
                  const SizedBox(height: 14),
                  _Kotak(children: [
                    Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: p.adaKurir ? Warna.karamelMuda : Warna.abuMuda,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.delivery_dining_rounded,
                            color: p.adaKurir ? Warna.karamel : Warna.samar),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.adaKurir ? p.kurirNama : 'Belum ada kurir',
                              style: Huruf.isi(15, tebal: FontWeight.w700)),
                          Text(p.adaKurir ? 'Kurir pengantar' : 'Pilih kurir untuk mengantar pesanan ini',
                              style: Huruf.isi(12.5, warna: Warna.abu)),
                        ]),
                      ),
                      if (p.aktif)
                        TextButton(
                          onPressed: () => pilihKurir(context, p),
                          child: Text(p.adaKurir ? 'Ganti' : 'Pilih',
                              style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.karamel)),
                        ),
                    ]),
                  ]),
                ],

                // ---------- Isi pesanan ----------
                const SizedBox(height: 14),
                _Kotak(children: [
                  for (final i in p.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        GambarMenu(i.gambar, foto: i.foto, ukuran: 46, radius: 12),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${i.jumlah}x ${i.nama}', style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                            if (i.pilihan.isNotEmpty) Text(i.pilihan, style: Huruf.isi(12, warna: Warna.abu)),
                            if (i.catatan.isNotEmpty)
                              Text('“${i.catatan}”', style: Huruf.isi(12, warna: Warna.karamel)),
                          ]),
                        ),
                        Text(rupiah(i.subtotal), style: Huruf.isi(14, tebal: FontWeight.w600)),
                      ]),
                    ),
                  Divider(color: Warna.garis),
                  _Baris('Subtotal', rupiah(p.subtotal)),
                  if (p.diskon > 0) _Baris('Voucher ${p.promoKode}', '-${rupiah(p.diskon)}'),
                  if (p.potonganPoin > 0) _Baris('Tukar ${p.poinDipakai} poin', '-${rupiah(p.potonganPoin)}'),
                  if (p.ongkir > 0) _Baris('Ongkir', rupiah(p.ongkir)),
                  _Baris('Total', rupiah(p.total), tebal: true),
                  _Baris('Pembayaran', p.metode),
                  if (p.rating > 0) _Baris('Nilai pembeli', '★' * p.rating),
                ]),

                // ---------- Lunas & batal ----------
                const SizedBox(height: 14),
                _Kotak(children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Sudah lunas', style: Huruf.isi(15, tebal: FontWeight.w600)),
                    subtitle: Text(p.lunas ? 'Pembayaran sudah diterima' : 'Tandai kalau pembeli sudah bayar',
                        style: Huruf.isi(12.5, warna: Warna.abu)),
                    value: p.lunas,
                    activeTrackColor: Warna.sukses,
                    onChanged: (v) => d.tandaiLunas(p, v),
                  ),
                ]),
                if (p.aktif) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () async {
                      if (await konfirmasi(context, 'Batalkan pesanan?', 'Pesanan ${p.kode} akan dibatalkan.',
                          ya: 'Batalkan')) {
                        d.ubahStatus(p, StatusPesanan.batal);
                      }
                    },
                    icon: Icon(Icons.close_rounded, color: Warna.merah),
                    label: Text('Batalkan pesanan', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.merah)),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Kotak extends StatelessWidget {
  final List<Widget> children;
  const _Kotak({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(18),
          boxShadow: bayangLembut,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _Baris extends StatelessWidget {
  final String kiri, kanan;
  final bool tebal;
  const _Baris(this.kiri, this.kanan, {this.tebal = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(kiri, style: Huruf.isi(13.5, warna: Warna.abu))),
          const SizedBox(width: 10),
          Flexible(
            child: Text(kanan,
                textAlign: TextAlign.right,
                style: Huruf.isi(tebal ? 17 : 13.5,
                    tebal: tebal ? FontWeight.w700 : FontWeight.w600, warna: tebal ? Warna.kopi : Warna.teks)),
          ),
        ]),
      );
}

/// Lembar pilihan kurir. Akun kurir diatur di Lainnya > Kelola akun.
Future<void> pilihKurir(BuildContext context, Pesanan p) => showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: StreamBuilder<List<Akun>>(
          stream: AuthService.instance.semuaAkun(),
          builder: (ctx, snap) {
            final kurir = (snap.data ?? const <Akun>[]).where((a) => a.kurir).toList();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pilih kurir', style: Huruf.judul(22)),
                  const SizedBox(height: 10),
                  if (!snap.hasData)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (kurir.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Belum ada akun kurir. Buka Lainnya > Kelola akun, lalu ubah peran salah satu akun menjadi Kurir.',
                        style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.5),
                      ),
                    )
                  else
                    for (final k in kurir)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Warna.karamel,
                          child: Text(k.inisial, style: Huruf.isi(15, tebal: FontWeight.w700, warna: Colors.white)),
                        ),
                        title: Text(k.nama, style: Huruf.isi(15, tebal: FontWeight.w600)),
                        subtitle: Text(k.wa.isEmpty ? k.email : k.wa, style: Huruf.isi(12.5, warna: Warna.abu)),
                        trailing: p.kurirUid == k.uid
                            ? Icon(Icons.check_circle_rounded, color: Warna.sukses)
                            : null,
                        onTap: () {
                          DataKafe.instance.tugaskanKurir(p, k);
                          Navigator.pop(ctx);
                          tampilkanPesan(context, '${k.namaDepan} ditugaskan mengantar ${p.kode}');
                        },
                      ),
                  if (p.adaKurir)
                    TextButton(
                      onPressed: () {
                        DataKafe.instance.tugaskanKurir(p, null);
                        Navigator.pop(ctx);
                      },
                      child: Text('Lepas kurir', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.merah)),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
