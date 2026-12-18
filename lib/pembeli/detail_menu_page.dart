import 'package:flutter/material.dart';

import '../models/menu.dart';
import '../models/pesanan.dart';
import '../services/keranjang.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/animasi.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/kartu_menu.dart';
import '../widgets/ui_dasar.dart';
import '../widgets/ulasan.dart';

// =====================================================================
//  DETAIL & KUSTOM MENU
//  Minuman: ukuran, susu, gula, suhu, ekstra.  Roti/kue: disajikan.
// =====================================================================

class DetailMenuPage extends StatefulWidget {
  final Menu menu;
  const DetailMenuPage({super.key, required this.menu});

  @override
  State<DetailMenuPage> createState() => _DetailMenuPageState();
}

class _DetailMenuPageState extends State<DetailMenuPage> {
  int _ukuran = 1; // M
  int _susu = 0;
  int _gula = 0;
  late int _suhu = widget.menu.gambar == Gambar.esKopi || widget.menu.gambar == Gambar.teh ? 1 : 0;
  final Set<int> _ekstra = {};
  int _sajian = 0;
  int _jumlah = 1;
  final _catatan = TextEditingController();

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  bool get _kopi => widget.menu.kategori == Kategori.kopi;

  int get _hargaSatu {
    final m = widget.menu;
    if (!m.minuman) return m.harga;
    var h = m.harga + Kustom.ukuran[_ukuran].$2;
    h += Kustom.susu[_susu].$2;
    for (final e in _ekstra) {
      h += Kustom.ekstra[e].$2;
    }
    return h;
  }

  String get _ringkasan {
    final m = widget.menu;
    if (!m.minuman) return _sajian == 0 ? '' : Kustom.sajian[_sajian];
    return [
      Kustom.ukuran[_ukuran].$1,
      Kustom.es[_suhu],
      Kustom.susu[_susu].$1,
      if (_gula != 0) Kustom.gula[_gula],
      for (final e in (_ekstra.toList()..sort())) Kustom.ekstra[e].$1,
    ].join(' · ');
  }

  void _tambah() {
    final m = widget.menu;
    Keranjang.instance.tambah(ItemPesanan(
      menuId: m.id,
      nama: m.nama,
      gambar: m.gambar,
      foto: m.foto,
      harga: _hargaSatu,
      jumlah: _jumlah,
      pilihan: _ringkasan,
      catatan: _catatan.text.trim(),
    ));
    Navigator.pop(context);
    tampilkanPesan(context, '${m.nama} masuk keranjang 🧺');
  }

  Widget _judul(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
        child: Text(t, style: Huruf.isi(15, tebal: FontWeight.w700)),
      );

  Widget _pilihan(List<String> daftar, int dipilih, ValueChanged<int> onPilih, {List<int>? tambahan}) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < daftar.length; i++)
            ChoiceChip(
              label: Text(tambahan != null && tambahan[i] > 0
                  ? '${daftar[i]}  +${(tambahan[i] / 1000).round()}rb'
                  : daftar[i]),
              selected: i == dipilih,
              showCheckmark: false,
              onSelected: (_) => onPilih(i),
              selectedColor: Warna.kopi,
              backgroundColor: Warna.kartu,
              side: BorderSide(color: i == dipilih ? Warna.kopi : Warna.garis),
              shape: const StadiumBorder(),
              labelStyle: Huruf.isi(13.5,
                  tebal: FontWeight.w600, warna: i == dipilih ? Colors.white : Warna.teks),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final m = widget.menu;
    return Scaffold(
      body: Batas(
        lebarMaks: 620,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // ---------- Gambar besar ----------
                  SliverAppBar(
                    pinned: true,
                    expandedHeight: 300,
                    backgroundColor: Warna.kopiMuda,
                    surfaceTintColor: Warna.kopiMuda,
                    leading: Padding(
                      padding: const EdgeInsets.all(6),
                      child: IconButton.filledTonal(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    ),
                    actions: [
                      Padding(padding: const EdgeInsets.only(right: 14), child: TombolFavorit(m.id, ukuran: 22)),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: FotoMenu(
                        m.foto.isEmpty ? '-' : m.foto,
                        cadangan: Container(
                          color: Warna.kopiMuda,
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SizedBox(
                              width: 250,
                              height: 250,
                              child: CustomPaint(painter: LukisMenu(m.gambar, 0, piring: true)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    sliver: SliverList.list(children: [
                      Muncul(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Text(m.nama, style: Huruf.judul(28))),
                            Text(rupiah(m.harga), style: Huruf.isi(19, tebal: FontWeight.w700, warna: Warna.kopi)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      BintangMenu(m.id, ukuran: 13, tambahan: m.kategori),
                      const SizedBox(height: 6),
                      Text(m.deskripsi, style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.5)),

                      if (m.minuman) ...[
                        _judul('Ukuran'),
                        Row(children: [
                          for (var i = 0; i < Kustom.ukuran.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _TombolUkuran(
                                huruf: Kustom.ukuran[i].$1,
                                tambahan: Kustom.ukuran[i].$2,
                                skala: 0.75 + i * 0.15,
                                dipilih: _ukuran == i,
                                onTap: () => setState(() => _ukuran = i),
                              ),
                            ),
                        ]),
                        _judul('Suhu'),
                        _pilihan(Kustom.es, _suhu, (v) => setState(() => _suhu = v)),
                        if (_kopi || m.gambar == Gambar.matcha || m.gambar == Gambar.cokelat) ...[
                          _judul('Susu'),
                          _pilihan([for (final s in Kustom.susu) s.$1], _susu, (v) => setState(() => _susu = v),
                              tambahan: [for (final s in Kustom.susu) s.$2]),
                        ],
                        _judul('Tingkat manis'),
                        _pilihan(Kustom.gula, _gula, (v) => setState(() => _gula = v)),
                        _judul('Tambahan'),
                        for (var i = 0; i < Kustom.ekstra.length; i++)
                          if (_kopi || i > 0)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              value: _ekstra.contains(i),
                              activeColor: Warna.kopi,
                              onChanged: (v) => setState(() => v == true ? _ekstra.add(i) : _ekstra.remove(i)),
                              title: Text(Kustom.ekstra[i].$1, style: Huruf.isi(14)),
                              secondary: Text('+${rupiah(Kustom.ekstra[i].$2)}',
                                  style: Huruf.isi(13, warna: Warna.abu)),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                      ] else ...[
                        _judul('Disajikan'),
                        _pilihan(Kustom.sajian, _sajian, (v) => setState(() => _sajian = v)),
                      ],

                      _judul('Catatan (opsional)'),
                      TextField(
                        controller: _catatan,
                        maxLength: 80,
                        decoration: InputDecoration(
                          hintText: m.minuman ? 'Contoh: esnya dipisah' : 'Contoh: potong dua',
                          filled: true,
                          fillColor: Warna.kartu,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),

                      // ---------- Penilaian produk (ulasan pembeli) ----------
                      const SizedBox(height: 18),
                      PenilaianProduk(m),
                    ]),
                  ),
                ],
              ),
            ),

            // ---------- Bawah: jumlah + tombol ----------
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: Warna.kartu,
                border: Border(top: BorderSide(color: Warna.garis)),
              ),
              child: SafeArea(
                top: false,
                child: Row(children: [
                  PengaturJumlah(nilai: _jumlah, minimal: 1, onUbah: (v) => setState(() => _jumlah = v)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: _tambah,
                        style: FilledButton.styleFrom(
                          backgroundColor: Warna.kopi,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: FittedBox(
                          child: Text('Tambah · ${rupiah(_hargaSatu * _jumlah)}',
                              style: Huruf.isi(15.5, tebal: FontWeight.w700, warna: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol ukuran berbentuk cangkir kecil (S, M, L).
class _TombolUkuran extends StatelessWidget {
  final String huruf;
  final int tambahan;
  final double skala;
  final bool dipilih;
  final VoidCallback onTap;
  const _TombolUkuran({
    required this.huruf,
    required this.tambahan,
    required this.skala,
    required this.dipilih,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 72,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: dipilih ? Warna.kopi : Warna.kartu,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: dipilih ? Warna.kopi : Warna.garis),
          ),
          child: Column(children: [
            Icon(Icons.local_cafe_rounded, size: 30 * skala, color: dipilih ? Colors.white : Warna.kopi),
            const SizedBox(height: 4),
            Text(huruf, style: Huruf.isi(14, tebal: FontWeight.w700, warna: dipilih ? Colors.white : Warna.teks)),
            Text(tambahan == 0 ? 'standar' : '+${(tambahan / 1000).round()}rb',
                style: Huruf.isi(10.5, warna: dipilih ? Colors.white70 : Warna.abu)),
          ]),
        ),
      );
}
