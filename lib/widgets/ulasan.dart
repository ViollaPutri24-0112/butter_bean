import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/menu.dart';
import '../models/pesanan.dart';
import '../models/ulasan.dart';
import '../services/data_kafe.dart';
import '../theme/app_theme.dart';
import 'ilustrasi_menu.dart';
import 'kartu_menu.dart' show bukaDetailMenu;
import 'ui_dasar.dart';

// =====================================================================
//  ULASAN ALA SHOPEE
//  - BintangMenu      : "★ 4,8 (12)" kecil di kartu menu
//  - PenilaianProduk  : ringkasan + 3 ulasan terbaru di detail menu
//  - SemuaUlasanPage  : semua ulasan + saring per bintang
//  - bukaFormUlasan   : pembeli memberi bintang & komentar per menu
//  - KataPembeli      : ulasan terbaru semua menu di Beranda
// =====================================================================

const _kuningBintang = Color(0xFFFFB300);

/// Deretan bintang (penuh / kosong).
class BarisBintang extends StatelessWidget {
  final int nilai;
  final double ukuran;
  const BarisBintang(this.nilai, {super.key, this.ukuran = 14});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= nilai ? Icons.star_rounded : Icons.star_outline_rounded,
            size: ukuran,
            color: i <= nilai ? _kuningBintang : Warna.samar,
          ),
      ]);
}

/// "★ 4,8 (12)" — atau "Belum ada ulasan" kalau masih kosong.
class BintangMenu extends StatelessWidget {
  final String menuId;
  final double ukuran;
  final String? tambahan;

  /// Teks berwarna emas (seperti di kartu menu Shopee).
  final bool emas;
  const BintangMenu(this.menuId, {super.key, this.ukuran = 12, this.tambahan, this.emas = false});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: DataKafe.instance,
        builder: (context, _) {
          final n = DataKafe.instance.nilaiMenu(menuId);
          final pisah = emas ? '  •  ' : ' · ';
          final warnaTeks = emas ? const Color(0xFFA8740F) : Warna.abu;
          return Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.star_rounded,
                size: ukuran + 3, color: n.jumlah == 0 && !emas ? Warna.samar : _kuningBintang),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                n.jumlah == 0
                    ? 'Baru${tambahan == null ? '' : '$pisah$tambahan'}'
                    : '${n.rataTeks} (${n.jumlah})${tambahan == null ? '' : '$pisah$tambahan'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Huruf.isi(ukuran, tebal: FontWeight.w600, warna: warnaTeks),
              ),
            ),
          ]);
        },
      );
}

// ---------------------------------------------------------------------
//  Penilaian Produk (di halaman detail menu)
// ---------------------------------------------------------------------

class PenilaianProduk extends StatelessWidget {
  final Menu menu;
  const PenilaianProduk(this.menu, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: DataKafe.instance,
        builder: (context, _) {
          final semua = DataKafe.instance.ulasanMenu(menu.id);
          final n = NilaiMenu.dari(semua);
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Warna.kartu,
              borderRadius: BorderRadius.circular(20),
              boxShadow: bayangLembut,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('Penilaian Produk', style: Huruf.isi(16, tebal: FontWeight.w700)),
                const Spacer(),
                if (semua.isNotEmpty)
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SemuaUlasanPage(menu: menu)),
                    ),
                    child: Text('Lihat semua ›',
                        style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
                  ),
              ]),
              const SizedBox(height: 12),
              if (semua.isEmpty)
                Row(children: [
                  const BarisBintang(0, ukuran: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Belum ada ulasan. Jadilah yang pertama mencoba!',
                        style: Huruf.isi(13, warna: Warna.abu)),
                  ),
                ])
              else ...[
                _Ringkasan(n),
                const SizedBox(height: 6),
                for (final u in semua.take(3)) ...[
                  Divider(color: Warna.garis, height: 24),
                  KartuUlasan(u),
                ],
              ],
            ]),
          );
        },
      );
}

/// Angka besar + bar jumlah per bintang.
class _Ringkasan extends StatelessWidget {
  final NilaiMenu n;
  const _Ringkasan(this.n);

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Column(children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: n.rataTeks, style: Huruf.isi(32, tebal: FontWeight.w700, warna: Warna.karamel)),
            TextSpan(text: '/5', style: Huruf.isi(14, warna: Warna.abu)),
          ])),
          BarisBintang(n.rata.round(), ukuran: 15),
          const SizedBox(height: 2),
          Text('${n.jumlah} ulasan', style: Huruf.isi(12, warna: Warna.abu)),
        ]),
        const SizedBox(width: 18),
        Expanded(
          child: Column(children: [
            for (var b = 5; b >= 1; b--)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: Row(children: [
                  SizedBox(width: 12, child: Text('$b', style: Huruf.isi(11.5, warna: Warna.abu))),
                  const Icon(Icons.star_rounded, size: 12, color: _kuningBintang),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: n.jumlah == 0 ? 0 : n.jumlahPer[b - 1] / n.jumlah,
                        minHeight: 6,
                        backgroundColor: Warna.abuMuda,
                        color: _kuningBintang,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 26,
                    child: Text('${n.jumlahPer[b - 1]}',
                        textAlign: TextAlign.right, style: Huruf.isi(11.5, warna: Warna.abu)),
                  ),
                ]),
              ),
          ]),
        ),
      ]);
}

/// Satu ulasan: inisial, nama samar, bintang, tanggal, komentar.
class KartuUlasan extends StatelessWidget {
  final Ulasan u;

  /// Admin: tampilkan tombol Balas / Ubah balasan.
  final bool bisaBalas;
  const KartuUlasan(this.u, {super.key, this.bisaBalas = false});

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: Warna.karamelMuda,
          child: Text(u.nama.isEmpty ? '?' : u.nama[0].toUpperCase(),
              style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.karamel)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(u.namaSamar, style: Huruf.isi(13.5, tebal: FontWeight.w600))),
              if (u.contoh) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: Warna.abuMuda, borderRadius: BorderRadius.circular(6)),
                  child: Text('Contoh', style: Huruf.isi(10, tebal: FontWeight.w700, warna: Warna.abu)),
                ),
              ],
            ]),
            const SizedBox(height: 2),
            Row(children: [
              BarisBintang(u.bintang, ukuran: 13),
              const SizedBox(width: 8),
              Text(tglPendek(u.dibuat), style: Huruf.isi(11.5, warna: Warna.abu)),
            ]),
            if (u.komentar.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(u.komentar, style: Huruf.isi(13.5, tinggi: 1.45)),
            ],
            // ---------- Respon Penjual ----------
            if (u.sudahDibalas) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Warna.abuMuda, borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.storefront_rounded, size: 14, color: Warna.karamel),
                    const SizedBox(width: 5),
                    Text('Respon Penjual', style: Huruf.isi(12, tebal: FontWeight.w700, warna: Warna.karamel)),
                  ]),
                  const SizedBox(height: 4),
                  Text(u.balasan, style: Huruf.isi(12.5, tinggi: 1.4)),
                ]),
              ),
            ],
            if (bisaBalas)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => bukaBalasUlasan(context, u),
                  icon: Icon(u.sudahDibalas ? Icons.edit_outlined : Icons.reply_rounded, size: 18, color: Warna.karamel),
                  label: Text(u.sudahDibalas ? 'Ubah balasan' : 'Balas',
                      style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
                ),
              ),
          ]),
        ),
      ]);
}

// ---------------------------------------------------------------------
//  Semua ulasan + saring
// ---------------------------------------------------------------------

class SemuaUlasanPage extends StatefulWidget {
  final Menu menu;
  const SemuaUlasanPage({super.key, required this.menu});

  @override
  State<SemuaUlasanPage> createState() => _SemuaUlasanPageState();
}

class _SemuaUlasanPageState extends State<SemuaUlasanPage> {
  int _saring = 0; // 0 = semua, 1..5 = bintang, 6 = dengan komentar

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Warna.krem,
        appBar: AppBar(
          backgroundColor: Warna.krem,
          title: Text('Ulasan ${widget.menu.nama}', style: Huruf.isi(17, tebal: FontWeight.w700)),
        ),
        body: ListenableBuilder(
          listenable: DataKafe.instance,
          builder: (context, _) {
            final semua = DataKafe.instance.ulasanMenu(widget.menu.id);
            final n = NilaiMenu.dari(semua);
            final tampil = semua.where((u) {
              if (_saring == 0) return true;
              if (_saring == 6) return u.komentar.isNotEmpty;
              return u.bintang == _saring;
            }).toList();
            final pilihan = <(int, String)>[
              (0, 'Semua'),
              for (var b = 5; b >= 1; b--) (b, '$b ★ (${n.jumlahPer[b - 1]})'),
              (6, 'Dengan komentar'),
            ];
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
              children: [
                Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: GambarMenu(widget.menu.gambar, foto: widget.menu.foto, ukuran: 64, radius: 14),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: _Ringkasan(n)),
                ]),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (k, label) in pilihan)
                    ChoiceChip(
                      label: Text(label, style: Huruf.isi(12.5, tebal: FontWeight.w600)),
                      selected: _saring == k,
                      selectedColor: Warna.karamelMuda,
                      side: BorderSide(color: _saring == k ? Warna.karamel : Warna.garis),
                      onSelected: (_) => setState(() => _saring = k),
                    ),
                ]),
                const SizedBox(height: 10),
                if (tampil.isEmpty)
                  const PesanKosong('Belum ada ulasan di pilihan ini.', ikon: Icons.rate_review_outlined)
                else
                  for (final u in tampil)
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Warna.kartu, borderRadius: BorderRadius.circular(16)),
                      child: KartuUlasan(u),
                    ),
              ],
            );
          },
        ),
      );
}

// ---------------------------------------------------------------------
//  Formulir ulasan (pembeli, setelah pesanan selesai)
// ---------------------------------------------------------------------

Future<void> bukaFormUlasan(BuildContext context, Pesanan p) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Warna.krem,
      builder: (_) => _FormUlasan(p),
    );

class _FormUlasan extends StatefulWidget {
  final Pesanan p;
  const _FormUlasan(this.p);

  @override
  State<_FormUlasan> createState() => _FormUlasanState();
}

class _FormUlasanState extends State<_FormUlasan> {
  // Satu ulasan per menu (pesanan bisa berisi menu yang sama 2x).
  late final Map<String, ItemPesanan> _menu = {for (final i in widget.p.items) i.menuId: i};
  late final Map<String, int> _bintang = {for (final k in _menu.keys) k: 5};
  late final Map<String, TextEditingController> _komentar = {
    for (final k in _menu.keys) k: TextEditingController(),
  };
  bool _proses = false;

  static const _kesan = ['Sangat buruk', 'Buruk', 'Biasa', 'Enak', 'Enak banget!'];

  @override
  void dispose() {
    for (final c in _komentar.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _kirim() async {
    setState(() => _proses = true);
    try {
      await DataKafe.instance.kirimUlasan(widget.p, {
        for (final k in _menu.keys) k: (_bintang[k]!, _komentar[k]!.text),
      });
      if (!mounted) return;
      Navigator.pop(context);
      tampilkanPesan(context, 'Terima kasih atas ulasanmu! ⭐');
    } catch (e) {
      if (mounted) {
        setState(() => _proses = false);
        tampilkanPesan(context, 'Gagal mengirim ulasan: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Text('Nilai pesananmu', style: Huruf.judul(24)),
              Text('${widget.p.kode} · ulasanmu membantu pembeli lain', style: Huruf.isi(13, warna: Warna.abu)),
              const SizedBox(height: 14),
              for (final e in _menu.entries)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Warna.kartu, borderRadius: BorderRadius.circular(18)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      GambarMenu(e.value.gambar, foto: e.value.foto, ukuran: 48, radius: 12),
                      const SizedBox(width: 12),
                      Expanded(child: Text(e.value.nama, style: Huruf.isi(15, tebal: FontWeight.w700))),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      for (var i = 1; i <= 5; i++)
                        GestureDetector(
                          onTap: () => setState(() => _bintang[e.key] = i),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(
                              i <= _bintang[e.key]! ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 34,
                              color: i <= _bintang[e.key]! ? _kuningBintang : Warna.samar,
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      Text(_kesan[_bintang[e.key]! - 1],
                          style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
                    ]),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _komentar[e.key],
                      maxLength: 300,
                      maxLines: 3,
                      minLines: 2,
                      style: Huruf.isi(14),
                      decoration: InputDecoration(
                        hintText: 'Ceritakan rasanya... (opsional)',
                        hintStyle: Huruf.isi(14, warna: Warna.samar),
                        filled: true,
                        fillColor: Warna.abuMuda,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ]),
                ),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _proses ? null : _kirim,
                  style: FilledButton.styleFrom(backgroundColor: Warna.karamel, shape: const StadiumBorder()),
                  child: _proses
                      ? const SizedBox(
                          width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('Kirim ulasan', style: Huruf.isi(16, tebal: FontWeight.w700, warna: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------------
//  "Kata Pembeli" di Beranda: ulasan terbaru semua menu
// ---------------------------------------------------------------------

Menu? _cariMenu(String id) {
  for (final m in DataKafe.instance.menu) {
    if (m.id == id) return m;
  }
  return null;
}

class KataPembeli extends StatelessWidget {
  const KataPembeli({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: DataKafe.instance,
        builder: (context, _) {
          final semua = DataKafe.instance.ulasan;
          if (semua.isEmpty) return const SizedBox.shrink();
          final n = NilaiMenu.dari(semua);
          // Yang ada komentarnya ditaruh di depan.
          final tampil = [
            ...semua.where((u) => u.komentar.isNotEmpty),
            ...semua.where((u) => u.komentar.isEmpty),
          ].take(10).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 10, 4),
              child: Row(children: [
                Expanded(child: Text('Kata Pembeli', style: Huruf.judul(20))),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SemuaUlasanKafePage()),
                  ),
                  child: Text('Lihat semua', style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Row(children: [
                const Icon(Icons.star_rounded, color: _kuningBintang, size: 20),
                const SizedBox(width: 4),
                Text(n.rataTeks, style: Huruf.isi(15, tebal: FontWeight.w700)),
                Text('  dari ${n.jumlah} ulasan pembeli', style: Huruf.isi(13, warna: Warna.abu)),
              ]),
            ),
            SizedBox(
              height: 158,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: tampil.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _KartuUlasanBeranda(tampil[i]),
              ),
            ),
          ]);
        },
      );
}

class _KartuUlasanBeranda extends StatelessWidget {
  final Ulasan u;
  const _KartuUlasanBeranda(this.u);

  @override
  Widget build(BuildContext context) {
    final m = _cariMenu(u.menuId);
    return GestureDetector(
      onTap: m == null ? null : () => bukaDetailMenu(context, m),
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(20),
          boxShadow: bayangLembut,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (m != null) ...[
              GambarMenu(m.gambar, foto: m.foto, ukuran: 40, radius: 10),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.menuNama.isEmpty ? (m?.nama ?? 'Menu') : u.menuNama,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: Huruf.isi(13.5, tebal: FontWeight.w700)),
                BarisBintang(u.bintang, ukuran: 13),
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              u.komentar.isEmpty ? 'Memberi ${u.bintang} bintang.' : '"${u.komentar}"',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Huruf.isi(13, tinggi: 1.4, warna: u.komentar.isEmpty ? Warna.abu : Warna.teks),
            ),
          ),
          Text('${u.namaSamar} · ${tglPendek(u.dibuat)}', style: Huruf.isi(11.5, warna: Warna.abu)),
        ]),
      ),
    );
  }
}

/// Semua ulasan dari semua menu, bisa disaring per bintang.
class SemuaUlasanKafePage extends StatefulWidget {
  const SemuaUlasanKafePage({super.key});

  @override
  State<SemuaUlasanKafePage> createState() => _SemuaUlasanKafePageState();
}

class _SemuaUlasanKafePageState extends State<SemuaUlasanKafePage> {
  int _saring = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Warna.krem,
        appBar: AppBar(
          backgroundColor: Warna.krem,
          title: Text('Kata Pembeli', style: Huruf.isi(17, tebal: FontWeight.w700)),
        ),
        body: ListenableBuilder(
          listenable: DataKafe.instance,
          builder: (context, _) {
            final semua = DataKafe.instance.ulasan;
            final n = NilaiMenu.dari(semua);
            final tampil = semua.where((u) {
              if (_saring == 0) return true;
              if (_saring == 6) return u.komentar.isNotEmpty;
              return u.bintang == _saring;
            }).toList();
            final pilihan = <(int, String)>[
              (0, 'Semua'),
              for (var b = 5; b >= 1; b--) (b, '$b ★ (${n.jumlahPer[b - 1]})'),
              (6, 'Dengan komentar'),
            ];
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Warna.kartu, borderRadius: BorderRadius.circular(20)),
                  child: _Ringkasan(n),
                ),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (k, label) in pilihan)
                    ChoiceChip(
                      label: Text(label, style: Huruf.isi(12.5, tebal: FontWeight.w600)),
                      selected: _saring == k,
                      selectedColor: Warna.karamelMuda,
                      side: BorderSide(color: _saring == k ? Warna.karamel : Warna.garis),
                      onSelected: (_) => setState(() => _saring = k),
                    ),
                ]),
                const SizedBox(height: 6),
                if (tampil.isEmpty)
                  const PesanKosong('Belum ada ulasan di pilihan ini.', ikon: Icons.rate_review_outlined)
                else
                  for (final u in tampil)
                    GestureDetector(
                      onTap: () {
                        final m = _cariMenu(u.menuId);
                        if (m != null) bukaDetailMenu(context, m);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: Warna.kartu, borderRadius: BorderRadius.circular(16)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(u.menuNama, style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Warna.karamel)),
                          const SizedBox(height: 6),
                          KartuUlasan(u),
                        ]),
                      ),
                    ),
              ],
            );
          },
        ),
      );
}

// ---------------------------------------------------------------------
//  Admin: balas ulasan & halaman Ulasan pembeli
// ---------------------------------------------------------------------

Future<void> bukaBalasUlasan(BuildContext context, Ulasan u) async {
  final teks = TextEditingController(text: u.balasan);
  final simpan = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Balas ulasan ${u.namaSamar}', style: Huruf.isi(17, tebal: FontWeight.w700)),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          BarisBintang(u.bintang, ukuran: 14),
          const SizedBox(width: 8),
          Expanded(child: Text(u.menuNama, style: Huruf.isi(12.5, warna: Warna.abu))),
        ]),
        if (u.komentar.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('"${u.komentar}"', style: Huruf.isi(13, tinggi: 1.4)),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: teks,
          autofocus: true,
          maxLength: 300,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Terima kasih kak, ditunggu orderan berikutnya! 🙏',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: Warna.karamel),
          child: const Text('Kirim balasan'),
        ),
      ],
    ),
  );
  if (simpan != true) return;
  try {
    await DataKafe.instance.balasUlasan(u, teks.text);
    if (context.mounted) tampilkanPesan(context, teks.text.trim().isEmpty ? 'Balasan dihapus' : 'Balasan terkirim');
  } catch (e) {
    if (context.mounted) tampilkanPesan(context, 'Gagal: $e');
  }
}

/// Daftar semua ulasan untuk admin, bisa dibalas satu per satu.
class UlasanAdminPage extends StatefulWidget {
  const UlasanAdminPage({super.key});

  @override
  State<UlasanAdminPage> createState() => _UlasanAdminPageState();
}

class _UlasanAdminPageState extends State<UlasanAdminPage> {
  bool _belumSaja = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Warna.krem,
        appBar: AppBar(
          backgroundColor: Warna.krem,
          title: Text('Ulasan pembeli', style: Huruf.isi(17, tebal: FontWeight.w700)),
        ),
        body: ListenableBuilder(
          listenable: DataKafe.instance,
          builder: (context, _) {
            final semua = DataKafe.instance.ulasan;
            final tampil = _belumSaja ? semua.where((u) => !u.sudahDibalas).toList() : semua;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Warna.kartu, borderRadius: BorderRadius.circular(20)),
                  child: _Ringkasan(NilaiMenu.dari(semua)),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, children: [
                  ChoiceChip(
                    label: Text('Semua (${semua.length})', style: Huruf.isi(12.5, tebal: FontWeight.w600)),
                    selected: !_belumSaja,
                    selectedColor: Warna.karamelMuda,
                    onSelected: (_) => setState(() => _belumSaja = false),
                  ),
                  ChoiceChip(
                    label: Text('Belum dibalas (${semua.where((u) => !u.sudahDibalas).length})',
                        style: Huruf.isi(12.5, tebal: FontWeight.w600)),
                    selected: _belumSaja,
                    selectedColor: Warna.karamelMuda,
                    onSelected: (_) => setState(() => _belumSaja = true),
                  ),
                ]),
                if (tampil.isEmpty)
                  const PesanKosong('Belum ada ulasan di sini.', ikon: Icons.rate_review_outlined)
                else
                  for (final u in tampil)
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.fromLTRB(14, 14, 8, 4),
                      decoration: BoxDecoration(color: Warna.kartu, borderRadius: BorderRadius.circular(16)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(u.menuNama, style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Warna.karamel)),
                        const SizedBox(height: 6),
                        KartuUlasan(u, bisaBalas: true),
                      ]),
                    ),
              ],
            );
          },
        ),
      );
}
