import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/format.dart';
import '../models/pesanan.dart';
import '../pembeli/profil_sheet.dart';
import '../services/auth_service.dart';
import '../services/data_kafe.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/kerangka.dart';
import '../widgets/motor_antar.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  MENU KURIR: Antaran · Riwayat · Akun
//  Kurir melihat semua pesanan yang diantar. Yang belum ada kurirnya
//  bisa diambil sendiri ("Ambil antaran ini"), atau dipilihkan admin.
//  Alur: Ambil antaran -> pesanan "siap" -> Ambil pesanan -> Sudah sampai.
// =====================================================================

final ValueNotifier<int> tabKurir = ValueNotifier(0);

class KurirShell extends StatelessWidget {
  const KurirShell({super.key});

  @override
  Widget build(BuildContext context) => Kerangka(
        tab: tabKurir,
        menu: const [
          ItemMenu(Icons.delivery_dining_outlined, Icons.delivery_dining, 'Antaran', _AntaranPage()),
          ItemMenu(Icons.history_rounded, Icons.history_rounded, 'Riwayat', _RiwayatPage()),
          ItemMenu(Icons.person_outline_rounded, Icons.person_rounded, 'Akun', _AkunKurirPage()),
        ],
      );
}

bool _hariIni(DateTime? t) {
  if (t == null) return false;
  final n = DateTime.now();
  return t.year == n.year && t.month == n.month && t.day == n.day;
}

/// Urutan tampil: sedang diantar, siap diambil, lalu yang masih disiapkan.
int _urut(Pesanan p) => switch (p.status) {
      StatusPesanan.diantar => 0,
      StatusPesanan.siap => 1,
      _ => 2,
    };

// ---------------------------------------------------------------------
//  ANTARAN
// ---------------------------------------------------------------------

class _AntaranPage extends StatelessWidget {
  const _AntaranPage();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([DataKafe.instance, AuthService.instance]),
        builder: (context, _) {
          final d = DataKafe.instance;
          final akun = AuthService.instance.akun;
          final saya = akun?.uid ?? '';
          final aktif = d.pesanan.where((p) => p.aktif && p.kurirUid == saya).toList()
            ..sort((a, b) {
              final u = _urut(a).compareTo(_urut(b));
              return u != 0 ? u : a.dibuat.compareTo(b.dibuat);
            });
          final tersedia = d.pesanan.where((p) => p.aktif && !p.adaKurir).toList()
            ..sort((a, b) => a.dibuat.compareTo(b.dibuat));
          final selesaiHariIni = d.pesanan
              .where((p) => p.kurirUid == saya && p.status == StatusPesanan.selesai && _hariIni(p.selesaiPada))
              .toList();
          final tunaiHariIni = selesaiHariIni
              .where((p) => p.metode == MetodeBayar.tunai)
              .fold<int>(0, (a, p) => a + p.total);
          final berjalan = aktif.where((p) => p.status == StatusPesanan.diantar).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            children: [
              // ---------- Sapaan ----------
              Muncul(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${sapaanWaktu()}, ${akun?.namaDepan ?? ''}',
                          style: Huruf.isi(14, warna: Warna.abu)),
                      const SizedBox(height: 2),
                      Text('Siap mengantar\nhari ini?', style: Huruf.judul(30)),
                    ]),
                  ),
                  const LogoKafe(ukuran: 46, denganTeks: false),
                ]),
              ),
              const SizedBox(height: 18),

              // ---------- Ringkasan ----------
              Muncul(
                urutan: 1,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: gradasiKopi(radius: 24),
                  child: Row(children: [
                    _Angka('${aktif.length}', 'Antaran\naktif'),
                    _Garis(),
                    _Angka('${selesaiHariIni.length}', 'Selesai\nhari ini'),
                    _Garis(),
                    _Angka(rupiah(tunaiHariIni), 'Uang tunai\nditerima'),
                  ]),
                ),
              ),

              // ---------- Peta pengantaran yang sedang berjalan ----------
              if (berjalan.isNotEmpty) ...[
                const SizedBox(height: 18),
                Muncul(urutan: 2, child: _PetaBerjalan(p: berjalan.first)),
              ],

              // ---------- Antaran yang belum ada kurirnya ----------
              if (tersedia.isNotEmpty) ...[
                const SizedBox(height: 22),
                Row(children: [
                  Text('Antaran tersedia', style: Huruf.isi(17, tebal: FontWeight.w700)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                    decoration: BoxDecoration(color: Warna.karamel, borderRadius: BorderRadius.circular(20)),
                    child: Text('${tersedia.length}',
                        style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Colors.white)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('Belum ada kurirnya. Ambil supaya jadi tugasmu.', style: Huruf.isi(13, warna: Warna.abu)),
                const SizedBox(height: 10),
                for (final p in tersedia)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _KartuAntaran(p),
                  ),
              ],

              const SizedBox(height: 22),
              Text('Tugas antaranku', style: Huruf.isi(17, tebal: FontWeight.w700)),
              const SizedBox(height: 10),
              if (!d.siap)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (aktif.isEmpty)
                PesanKosong(
                  tersedia.isEmpty
                      ? 'Belum ada pesanan yang perlu diantar.'
                      : 'Belum ada tugas. Ambil salah satu antaran tersedia di atas.',
                  ikon: Icons.delivery_dining_rounded,
                )
              else
                for (final (i, p) in aktif.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Muncul(urutan: 3 + i, child: _KartuAntaran(p)),
                  ),
            ],
          );
        },
      );
}

class _Angka extends StatelessWidget {
  final String angka, label;
  const _Angka(this.angka, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(angka, style: Huruf.isi(20, tebal: FontWeight.w700, warna: Colors.white)),
          ),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: Huruf.isi(11.5, warna: const Color(0xFFFFF3E6), tinggi: 1.3)),
        ]),
      );
}

class _Garis extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: const Color(0x40FFFFFF));
}

/// Peta simulasi: motor berangkat dari kafe menuju rumah pembeli, berulang.
class _PetaBerjalan extends StatefulWidget {
  final Pesanan p;
  const _PetaBerjalan({required this.p});

  @override
  State<_PetaBerjalan> createState() => _PetaBerjalanState();
}

class _PetaBerjalanState extends State<_PetaBerjalan> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        height: 190,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Tema.instance.gelap ? Warna.kartu : Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: bayangLembut,
        ),
        child: Stack(children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => CustomPaint(
                painter: PetaMotor(Curves.easeInOut.transform(_c.value), gelap: Tema.instance.gelap),
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Warna.karamel, borderRadius: BorderRadius.circular(20)),
              child: Text('Mengantar ${widget.p.kode} · ${widget.p.namaDepanPembeli}',
                  style: Huruf.isi(12, tebal: FontWeight.w700, warna: Colors.white)),
            ),
          ),
        ]),
      );
}

extension on Pesanan {
  String get namaDepanPembeli => nama.trim().split(' ').first;
}

class _KartuAntaran extends StatefulWidget {
  final Pesanan p;
  const _KartuAntaran(this.p);

  @override
  State<_KartuAntaran> createState() => _KartuAntaranState();
}

class _KartuAntaranState extends State<_KartuAntaran> {
  bool _proses = false;

  Future<void> _jalankan(Future<void> Function() aksi, String berhasil) async {
    setState(() => _proses = true);
    try {
      await aksi();
      if (mounted) tampilkanPesan(context, berhasil);
    } catch (e) {
      if (mounted) tampilkanPesan(context, 'Gagal: $e');
    }
    if (mounted) setState(() => _proses = false);
  }

  Future<void> _bukaPeta(String alamat) => launchUrl(
        Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(alamat)}'),
        mode: LaunchMode.externalApplication,
      );

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final d = DataKafe.instance;

    final punyaku = p.kurirUid == AuthService.instance.akun?.uid;
    final Widget tombol = !punyaku
        ? _TombolAksi(
            teks: 'Ambil antaran ini',
            ikon: Icons.add_task_rounded,
            proses: _proses,
            onTap: () => _jalankan(() => d.kurirKlaim(p), 'Antaran ${p.kode} jadi tugasmu ✓'),
          )
        : switch (p.status) {
      StatusPesanan.siap => _TombolAksi(
          teks: 'Ambil pesanan',
          ikon: Icons.shopping_bag_rounded,
          proses: _proses,
          onTap: () => _jalankan(() => d.kurirAmbil(p), 'Selamat mengantar! 🛵'),
        ),
      StatusPesanan.diantar => _TombolAksi(
          teks: 'Sudah sampai',
          ikon: Icons.where_to_vote_rounded,
          warna: Warna.sukses,
          proses: _proses,
          onTap: () async {
            final ok = await konfirmasi(
              context,
              'Pesanan sudah sampai?',
              p.bayarDiTempat
                  ? 'Pastikan kamu sudah menerima uang tunai ${rupiah(p.total)} dari ${p.nama}.'
                  : 'Pesanan ${p.kode} akan ditandai selesai.',
              ya: 'Sudah sampai',
            );
            if (ok) await _jalankan(() => d.kurirSampai(p), 'Antaran ${p.kode} selesai ✓');
          },
        ),
      _ => Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Warna.abuMuda, borderRadius: BorderRadius.circular(30)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.coffee_maker_rounded, size: 18, color: Warna.abu),
            const SizedBox(width: 8),
            Text('Masih disiapkan kafe', style: Huruf.isi(14, tebal: FontWeight.w600, warna: Warna.abu)),
          ]),
        ),
          };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(22),
        boxShadow: bayangLembut,
        border: p.status == StatusPesanan.diantar ? Border.all(color: Warna.karamel, width: 1.6) : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(p.kode, style: Huruf.isi(15, tebal: FontWeight.w700)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Warna.statusMuda(p.status), borderRadius: BorderRadius.circular(20)),
            child: Text(p.labelStatus,
                style: Huruf.isi(11.5, tebal: FontWeight.w700, warna: Warna.status(p.status))),
          ),
          const Spacer(),
          Text(jam(p.dibuat), style: Huruf.isi(12, warna: Warna.abu)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          CircleAvatar(
            backgroundColor: Warna.karamelMuda,
            child: Text(p.nama.isEmpty ? '?' : p.nama[0].toUpperCase(),
                style: Huruf.isi(16, tebal: FontWeight.w700, warna: Warna.karamel)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.nama, style: Huruf.isi(15, tebal: FontWeight.w700)),
              Text('${p.jumlahItem} item · ${rupiah(p.total)}', style: Huruf.isi(12.5, warna: Warna.abu)),
            ]),
          ),
          if (p.wa.isNotEmpty)
            IconButton.filledTonal(
              tooltip: 'Chat pembeli',
              onPressed: () => kirimWa(p.wa, 'Halo ${p.nama}, saya kurir Butter & Bean yang mengantar pesanan ${p.kode}.'),
              icon: const Icon(Icons.chat_rounded),
            ),
        ]),
        const SizedBox(height: 10),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: p.alamat.isEmpty ? null : () => _bukaPeta(p.alamat),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Warna.abuMuda, borderRadius: BorderRadius.circular(14)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.location_on_rounded, color: Warna.karamel, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(p.alamat.isEmpty ? 'Alamat belum diisi' : p.alamat,
                    style: Huruf.isi(13.5, tinggi: 1.4)),
              ),
              if (p.alamat.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text('Peta', style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Warna.karamel)),
              ],
            ]),
          ),
        ),
        if (p.catatan.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Catatan: ${p.catatan}', style: Huruf.isi(12.5, warna: Warna.abu)),
        ],
        if (p.bayarDiTempat) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: Warna.kuningMuda, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              Icon(Icons.payments_rounded, color: Warna.emas, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Tagih tunai ${rupiah(p.total)}',
                    style: Huruf.isi(13.5, tebal: FontWeight.w700)),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 14),
        tombol,
      ]),
    );
  }
}

class _TombolAksi extends StatelessWidget {
  final String teks;
  final IconData ikon;
  final Color? warna;
  final bool proses;
  final VoidCallback onTap;
  const _TombolAksi({required this.teks, required this.ikon, required this.proses, required this.onTap, this.warna});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 52,
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: proses ? null : onTap,
          icon: proses
              ? const SizedBox(
                  width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Icon(ikon),
          label: Text(teks, style: Huruf.isi(15.5, tebal: FontWeight.w700, warna: Colors.white)),
          style: FilledButton.styleFrom(
            backgroundColor: warna ?? Warna.karamel,
            shape: const StadiumBorder(),
          ),
        ),
      );
}

// ---------------------------------------------------------------------
//  RIWAYAT
// ---------------------------------------------------------------------

class _RiwayatPage extends StatelessWidget {
  const _RiwayatPage();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: DataKafe.instance,
        builder: (context, _) {
          final saya = AuthService.instance.akun?.uid ?? '';
          final selesai = DataKafe.instance.pesanan.where((p) => !p.aktif && p.kurirUid == saya).toList()
            ..sort((a, b) => (b.selesaiPada ?? b.dibuat).compareTo(a.selesaiPada ?? a.dibuat));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            children: [
              Text('Riwayat antaran', style: Huruf.judul(30)),
              const SizedBox(height: 4),
              Text('${selesai.where((p) => p.status == StatusPesanan.selesai).length} pesanan sudah kamu antar',
                  style: Huruf.isi(14, warna: Warna.abu)),
              const SizedBox(height: 16),
              if (selesai.isEmpty)
                const PesanKosong('Belum ada riwayat antaran.', ikon: Icons.history_rounded)
              else
                for (final p in selesai)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Warna.kartu,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: bayangLembut,
                    ),
                    child: Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: Warna.statusMuda(p.status), shape: BoxShape.circle),
                        child: Icon(
                          p.status == StatusPesanan.selesai ? Icons.check_rounded : Icons.close_rounded,
                          color: Warna.status(p.status),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${p.kode} · ${p.nama}', style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                          Text(tglPendek(p.selesaiPada ?? p.dibuat), style: Huruf.isi(12, warna: Warna.abu)),
                        ]),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(rupiah(p.total), style: Huruf.isi(14, tebal: FontWeight.w700)),
                        if (p.rating > 0)
                          Text('★' * p.rating, style: Huruf.isi(12, warna: Warna.emas)),
                      ]),
                    ]),
                  ),
            ],
          );
        },
      );
}

// ---------------------------------------------------------------------
//  AKUN
// ---------------------------------------------------------------------

class _AkunKurirPage extends StatelessWidget {
  const _AkunKurirPage();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AuthService.instance,
        builder: (context, _) {
          final a = AuthService.instance.akun;
          if (a == null) return const SizedBox();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: gradasiKopi(radius: 24),
                child: Row(children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Text(a.inisial,
                        style: Huruf.isi(22, tebal: FontWeight.w700, warna: const Color(0xFFD65F1C))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.nama, style: Huruf.isi(18, tebal: FontWeight.w700, warna: Colors.white)),
                      Text(a.email, style: Huruf.isi(12.5, warna: const Color(0xFFFFF3E6))),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0x33FFFFFF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('🛵 Kurir Butter & Bean',
                            style: Huruf.isi(11.5, tebal: FontWeight.w700, warna: Colors.white)),
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              if (a.wa.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Warna.kuningMuda, borderRadius: BorderRadius.circular(14)),
                  child: Text('Isi nomor WhatsApp-mu supaya pembeli bisa menghubungimu.',
                      style: Huruf.isi(13, tinggi: 1.4)),
                ),
              const SizedBox(height: 8),
              _Baris(Icons.edit_outlined, 'Ubah profil & WhatsApp', () => profilSheet(context)),
              _Baris(
                Tema.instance.gelap ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                Tema.instance.gelap ? 'Mode terang' : 'Mode gelap',
                Tema.instance.ganti,
              ),
              _Baris(Icons.logout_rounded, 'Keluar', () async {
                if (await konfirmasi(context, 'Keluar?', 'Kamu bisa masuk lagi kapan saja.', ya: 'Keluar')) {
                  AuthService.instance.keluar();
                }
              }, merah: true),
            ],
          );
        },
      );
}

class _Baris extends StatelessWidget {
  final IconData ikon;
  final String teks;
  final VoidCallback onTap;
  final bool merah;
  const _Baris(this.ikon, this.teks, this.onTap, {this.merah = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(children: [
                Icon(ikon, color: merah ? Warna.merah : Warna.karamel),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(teks,
                      style: Huruf.isi(15, tebal: FontWeight.w600, warna: merah ? Warna.merah : Warna.teks)),
                ),
                Icon(Icons.chevron_right_rounded, color: Warna.samar),
              ]),
            ),
          ),
        ),
      );
}
