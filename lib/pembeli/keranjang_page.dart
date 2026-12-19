import 'package:flutter/material.dart';

import '../models/pengaturan.dart';
import '../models/pesanan.dart';
import '../services/auth_service.dart';
import '../services/data_kafe.dart';
import '../services/keranjang.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/info_tutup.dart';
import '../widgets/kartu_menu.dart';
import '../widgets/ui_dasar.dart';
import '../widgets/voucher.dart';
import 'lacak_page.dart';
import 'profil_sheet.dart';

// =====================================================================
//  KERANJANG & CHECKOUT
//  Isi keranjang · ambil/antar · voucher · tukar poin · pembayaran
// =====================================================================

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({super.key});

  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  String _cara = CaraAmbil.ambil;
  Promo? _promo;
  Hadiah? _hadiah;
  int _bayar = 0;
  int _bank = 0;
  int _dompet = 0;
  final _catatan = TextEditingController();
  bool _mengirim = false;

  static const _metode = [
    (MetodeBayar.tunai, 'Bayar di kasir / ke kurir', Icons.payments_outlined),
    (MetodeBayar.qris, 'QRIS', Icons.qr_code_2_rounded),
    (MetodeBayar.transfer, 'Transfer bank', Icons.account_balance_outlined),
    (MetodeBayar.ewallet, 'E-wallet', Icons.account_balance_wallet_outlined),
  ];

  @override
  void initState() {
    super.initState();
    voucherDipilih.addListener(_dariVoucher);
    WidgetsBinding.instance.addPostFrameCallback((_) => _dariVoucher());
  }

  @override
  void dispose() {
    voucherDipilih.removeListener(_dariVoucher);
    _catatan.dispose();
    super.dispose();
  }

  void _dariVoucher() {
    final kode = voucherDipilih.value;
    if (kode == null || !mounted) return;
    final p = DataKafe.instance.pengaturan.promo(kode);
    if (p != null) setState(() => _promo = p);
    voucherDipilih.value = null;
  }

  String _metodeTeks() => switch (_metode[_bayar].$1) {
        MetodeBayar.transfer => 'Transfer ${MetodeBayar.bank[_bank]}',
        MetodeBayar.ewallet => 'E-wallet ${MetodeBayar.dompet[_dompet]}',
        final m => m,
      };

  Future<void> _pesan() async {
    if (!DataKafe.instance.pengaturan.bukaSekarang) {
      tampilkanPesan(context, 'Kafe sedang tutup, coba lagi saat jam buka ya');
      return;
    }
    final a = AuthService.instance.akun!;
    final k = Keranjang.instance;
    if (k.kosong) return;
    if (_cara == CaraAmbil.antar && (a.alamat.isEmpty || a.wa.isEmpty)) {
      tampilkanPesan(context, 'Lengkapi WhatsApp & alamat untuk diantar');
      profilSheet(context);
      return;
    }
    setState(() => _mengirim = true);
    try {
      final p = await DataKafe.instance.buatPesanan(
        pembeli: a,
        items: List.of(k.items),
        cara: _cara,
        alamat: a.alamat,
        metode: _metodeTeks(),
        catatan: _catatan.text,
        promo: _promo != null && _promo!.bisaDipakai(k.subtotal) ? _promo : null,
        hadiah: _hadiah != null && a.poin >= _hadiah!.poin ? _hadiah : null,
      );
      k.kosongkan();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LacakPage(id: p.id, baru: true)));
    } catch (e) {
      if (mounted) {
        setState(() => _mengirim = false);
        tampilkanPesan(context, 'Gagal memesan: $e');
      }
    }
  }

  Widget _judul(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Text(t, style: Huruf.isi(16, tebal: FontWeight.w700)),
      );

  Widget _chips(List<String> daftar, int dipilih, ValueChanged<int> onPilih) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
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
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: ListenableBuilder(
        listenable: Listenable.merge([Keranjang.instance, DataKafe.instance, AuthService.instance]),
        builder: (context, _) {
          final k = Keranjang.instance;
          final d = DataKafe.instance;
          final a = AuthService.instance.akun;
          if (a == null) return const SizedBox();
          if (k.kosong) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(color: Warna.kopiMuda, shape: BoxShape.circle),
                  child: Icon(Icons.shopping_bag_outlined, size: 50, color: Warna.kopi),
                ),
                const SizedBox(height: 14),
                Text('Keranjang masih kosong', style: Huruf.judul(20)),
                const SizedBox(height: 4),
                Text('Yuk pilih kopi & roti favoritmu.', style: Huruf.isi(14, warna: Warna.abu)),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(backgroundColor: Warna.kopi, shape: const StadiumBorder()),
                  child: const Text('Lihat menu'),
                ),
              ]),
            );
          }

          final sub = k.subtotal;
          final promoOk = _promo != null && _promo!.bisaDipakai(sub);
          final diskon = promoOk ? (sub * _promo!.persen / 100).round() : 0;
          final hadiahOk = _hadiah != null && a.poin >= _hadiah!.poin;
          final potPoin = hadiahOk ? _hadiah!.potongan : 0;
          final ongkir = _cara == CaraAmbil.antar ? d.pengaturan.ongkir : 0;
          final total = (sub - diskon - potPoin + ongkir) < 0 ? 0 : sub - diskon - potPoin + ongkir;

          return Batas(
            lebarMaks: 620,
            child: Column(children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 20),
                  children: [
                    // ---------- Isi keranjang ----------
                    for (var i = 0; i < k.items.length; i++)
                      Container(
                        margin: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Warna.kartu,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: bayangLembut,
                        ),
                        child: Row(children: [
                          GambarMenu(k.items[i].gambar, foto: k.items[i].foto, ukuran: 62, radius: 14),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(k.items[i].nama, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                              if (k.items[i].pilihan.isNotEmpty)
                                Text(k.items[i].pilihan,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Huruf.isi(11.5, warna: Warna.abu)),
                              if (k.items[i].catatan.isNotEmpty)
                                Text('“${k.items[i].catatan}”', style: Huruf.isi(11.5, warna: Warna.abu)),
                              const SizedBox(height: 4),
                              Text(rupiah(k.items[i].subtotal),
                                  style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.kopi)),
                            ]),
                          ),
                          PengaturJumlah(nilai: k.items[i].jumlah, onUbah: (v) => k.ubahJumlah(i, v)),
                        ]),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: TextButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.add_rounded, color: Warna.karamel),
                          label: Text('Tambah menu lain',
                              style: Huruf.isi(13.5, tebal: FontWeight.w700, warna: Warna.karamel)),
                        ),
                      ),
                    ),

                    // ---------- Cara ambil ----------
                    _judul('Cara ambil'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(children: [
                        for (final (kode, ikon, judul, sub2) in [
                          (CaraAmbil.ambil, Icons.storefront_rounded, 'Ambil sendiri', 'Tanpa ongkir'),
                          (CaraAmbil.antar, Icons.delivery_dining_rounded, 'Diantar',
                              '+${rupiah(d.pengaturan.ongkir)}'),
                        ])
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: kode == CaraAmbil.ambil ? 10 : 0),
                              child: GestureDetector(
                                onTap: () => setState(() => _cara = kode),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: _cara == kode ? Warna.kopiPilih : Warna.kartu,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                        color: _cara == kode ? Warna.kopi : Warna.garis, width: _cara == kode ? 2 : 1),
                                  ),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Icon(ikon, color: Warna.kopi, size: 28),
                                    const SizedBox(height: 6),
                                    Text(judul, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                                    Text(sub2, style: Huruf.isi(12, warna: Warna.abu)),
                                  ]),
                                ),
                              ),
                            ),
                          ),
                      ]),
                    ),
                    if (_cara == CaraAmbil.antar)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: InkWell(
                          onTap: () => profilSheet(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: a.alamat.isEmpty ? Warna.kuningMuda : Warna.kartu,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: bayangLembut,
                            ),
                            child: Row(children: [
                              Icon(Icons.location_on_rounded, color: Warna.karamel),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(a.alamat.isEmpty ? 'Atur alamat pengantaran' : a.alamat,
                                    style: Huruf.isi(13.5, tebal: FontWeight.w600)),
                              ),
                              Text('Ubah', style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.karamel)),
                            ]),
                          ),
                        ),
                      ),

                    // ---------- Voucher ----------
                    if (d.pengaturan.daftarPromo.isNotEmpty) ...[
                      _judul('Voucher'),
                      SizedBox(
                        height: 112,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          children: [
                            for (final v in d.pengaturan.daftarPromo)
                              Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: KartuVoucher(
                                  promo: v,
                                  hargaLayanan: sub,
                                  dipakai: _promo?.kode == v.kode,
                                  onPakai: () => setState(() => _promo = _promo?.kode == v.kode ? null : v),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],

                    // ---------- Tukar poin ----------
                    _judul('Tukar Butter Points (punya ${a.poin} poin)'),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          for (final h in Pengaturan.daftarHadiah)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(Icons.stars_rounded,
                                    size: 18, color: _hadiah == h ? Colors.white : Warna.karamel),
                                label: Text('${h.nama} · ${h.poin} poin'),
                                selected: _hadiah == h,
                                showCheckmark: false,
                                onSelected: a.poin >= h.poin
                                    ? (_) => setState(() => _hadiah = _hadiah == h ? null : h)
                                    : null,
                                selectedColor: Warna.karamel,
                                backgroundColor: Warna.kartu,
                                side: BorderSide(color: _hadiah == h ? Warna.karamel : Warna.garis),
                                labelStyle: Huruf.isi(12.5,
                                    tebal: FontWeight.w600,
                                    warna: _hadiah == h
                                        ? Colors.white
                                        : (a.poin >= h.poin ? Warna.teks : Warna.samar)),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // ---------- Pembayaran ----------
                    _judul('Pembayaran'),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Warna.kartu,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: bayangLembut,
                      ),
                      child: Column(children: [
                        for (var i = 0; i < _metode.length; i++)
                          Container(
                            color: i == _bayar ? Warna.kopiPilih : null,
                            child: Column(children: [
                              ListTile(
                                onTap: () => setState(() => _bayar = i),
                                leading: Icon(_metode[i].$3, color: Warna.kopi),
                                title: Text(_metode[i].$2, style: Huruf.isi(14.5, tebal: FontWeight.w600)),
                                trailing: Icon(
                                    i == _bayar ? Icons.radio_button_checked : Icons.radio_button_off,
                                    color: Warna.kopi),
                              ),
                              if (i == _bayar && _metode[i].$1 == MetodeBayar.transfer)
                                _chips(MetodeBayar.bank, _bank, (v) => setState(() => _bank = v)),
                              if (i == _bayar && _metode[i].$1 == MetodeBayar.ewallet)
                                _chips(MetodeBayar.dompet, _dompet, (v) => setState(() => _dompet = v)),
                            ]),
                          ),
                      ]),
                    ),

                    _judul('Catatan untuk barista (opsional)'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        controller: _catatan,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Contoh: tolong pisahkan sedotan',
                          filled: true,
                          fillColor: Warna.kartu,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),

                    // ---------- Ringkasan ----------
                    _judul('Ringkasan'),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Warna.kartu,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: bayangLembut,
                      ),
                      child: Column(children: [
                        _Baris('Subtotal (${k.jumlah} item)', rupiah(sub)),
                        if (diskon > 0) _Baris('Voucher ${_promo!.kode}', '-${rupiah(diskon)}', hijau: true),
                        if (_promo != null && !promoOk)
                          _Baris('Voucher ${_promo!.kode}', 'Min. ${rupiah(_promo!.minimal)}', merah: true),
                        if (potPoin > 0) _Baris('Tukar ${_hadiah!.poin} poin', '-${rupiah(potPoin)}', hijau: true),
                        if (ongkir > 0) _Baris('Ongkir', rupiah(ongkir)),
                        Divider(height: 20, color: Warna.garis),
                        _Baris('Total', rupiah(total), besar: true),
                        const SizedBox(height: 4),
                        Row(children: [
                          Icon(Icons.stars_rounded, size: 16, color: Warna.karamel),
                          const SizedBox(width: 4),
                          Text('Dapat ${total ~/ 1000} poin setelah selesai',
                              style: Huruf.isi(12, warna: Warna.karamel)),
                        ]),
                      ]),
                    ),
                  ],
                ),
              ),

              // ---------- Tombol pesan ----------
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: BoxDecoration(
                  color: Warna.kartu,
                  border: Border(top: BorderSide(color: Warna.garis)),
                ),
                child: SafeArea(
                  top: false,
                  child: StatusBuka(
                    builder: (context, buka) => Column(mainAxisSize: MainAxisSize.min, children: [
                      if (!buka) const InfoTutup(padding: EdgeInsets.only(bottom: 10)),
                      TombolUtama(
                        teks: _mengirim
                            ? 'Mengirim pesanan...'
                            : buka
                                ? 'Pesan sekarang · ${rupiah(total)}'
                                : 'Kafe tutup · belum bisa pesan',
                        panah: false,
                        onPressed: _mengirim || !buka ? null : _pesan,
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  final String kiri, kanan;
  final bool besar, hijau, merah;
  const _Baris(this.kiri, this.kanan, {this.besar = false, this.hijau = false, this.merah = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(
            child: Text(kiri, style: Huruf.isi(besar ? 16 : 14, tebal: besar ? FontWeight.w700 : FontWeight.w400,
                warna: besar ? Warna.teks : Warna.abu)),
          ),
          Text(kanan,
              style: Huruf.isi(besar ? 19 : 14,
                  tebal: besar ? FontWeight.w700 : FontWeight.w600,
                  warna: hijau ? Warna.sukses : (merah ? Warna.merah : (besar ? Warna.kopi : Warna.teks)))),
        ]),
      );
}
