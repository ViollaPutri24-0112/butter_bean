import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/akun.dart';
import '../models/pengaturan.dart';
import '../services/auth_service.dart';
import '../services/data_kafe.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/hiasan.dart';
import '../widgets/ui_dasar.dart';
import '../widgets/ulasan.dart';

// =====================================================================
//  LAINNYA (admin)
//  Profil kafe · WhatsApp · ongkir · voucher · akun · mode gelap
// =====================================================================

class LainnyaAdminPage extends StatelessWidget {
  const LainnyaAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([DataKafe.instance, AuthService.instance, Tema.instance]),
      builder: (context, _) {
        final p = DataKafe.instance.pengaturan;
        final a = AuthService.instance.akun;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            Text('Lainnya', style: Huruf.judul(30)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(20),
              clipBehavior: Clip.antiAlias,
              decoration: gradasiKopi(radius: 24),
              child: Row(children: [
                const TandaKafe(ukuran: 54, warna: Colors.white),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.namaKafe, style: Huruf.serif(26, warna: Colors.white)),
                    Text('Buka ${p.jamBuka}', style: Huruf.isi(13, warna: const Color(0xFFFFF3E6))),
                  ]),
                ),
                IconButton(
                  onPressed: () => _profil(context, p),
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            if (a != null)
              _Grup(children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Warna.kopiMuda,
                    child: Text(a.inisial, style: Huruf.isi(15, tebal: FontWeight.w700, warna: Warna.kopi)),
                  ),
                  title: Text(a.nama, style: Huruf.isi(15, tebal: FontWeight.w700)),
                  subtitle: Text('Admin · ${a.email}', style: Huruf.isi(12.5, warna: Warna.abu)),
                  trailing: TextButton(
                    onPressed: AuthService.instance.keluar,
                    child: Text('Keluar', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.merah)),
                  ),
                ),
              ]),
            const SizedBox(height: 14),
            _Grup(children: [
              SwitchListTile(
                secondary: Icon(Icons.dark_mode_outlined, color: Warna.kopi),
                title: Text('Mode gelap', style: Huruf.isi(15, tebal: FontWeight.w600)),
                value: Tema.instance.gelap,
                activeTrackColor: Warna.kopi,
                onChanged: (_) => Tema.instance.ganti(),
              ),
              SwitchListTile(
                secondary: Icon(Icons.nightlight_outlined, color: Warna.kopi),
                title: Text('Tutup sementara', style: Huruf.isi(15, tebal: FontWeight.w600)),
                subtitle: Text(
                  p.tutupSementara
                      ? 'Pembeli tidak bisa memesan sampai ini dimatikan'
                      : p.bukaSekarang
                          ? 'Sekarang buka · ${p.jamBuka}'
                          : 'Sekarang di luar jam buka · ${p.jamBuka}',
                  style: Huruf.isi(12.5, warna: Warna.abu),
                ),
                value: p.tutupSementara,
                activeTrackColor: Warna.kopi,
                onChanged: (v) => DataKafe.instance.simpanPengaturan(p.salin(tutupSementara: v)),
              ),
              _Menu(
                ikon: Icons.chat_outlined,
                judul: 'Nomor WhatsApp kafe',
                sub: p.waUsaha.isEmpty ? '⚠️ Belum diisi, pembeli belum bisa chat' : p.waUsaha,
                onTap: () => _profil(context, p),
              ),
              if (p.waUsaha.isNotEmpty)
                _Menu(
                  ikon: Icons.send_outlined,
                  judul: 'Tes nomor WhatsApp',
                  sub: 'Buka WhatsApp ke nomor kafe',
                  onTap: () => kirimWa(p.waUsaha, 'Tes dari aplikasi ${p.namaKafe} ✅'),
                ),
              _Menu(
                ikon: Icons.delivery_dining_outlined,
                judul: 'Ongkir antar',
                sub: rupiah(p.ongkir),
                onTap: () => _profil(context, p),
              ),
              _Menu(
                ikon: Icons.local_offer_outlined,
                judul: 'Voucher promo',
                sub: p.daftarPromo.isEmpty
                    ? 'Belum ada voucher'
                    : p.daftarPromo.map((x) => '${x.kode} ${x.persen}%').join(', '),
                onTap: () => _voucher(context, p),
              ),
              _Menu(
                ikon: Icons.rate_review_outlined,
                judul: 'Ulasan pembeli',
                sub: DataKafe.instance.ulasan.isEmpty
                    ? 'Belum ada ulasan'
                    : '${DataKafe.instance.ulasan.length} ulasan · '
                        '${DataKafe.instance.ulasan.where((u) => !u.sudahDibalas).length} belum dibalas',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UlasanAdminPage())),
              ),
              _Menu(
                ikon: Icons.auto_awesome_outlined,
                judul: DataKafe.instance.adaDataContoh ? 'Hapus data contoh' : 'Isi data contoh',
                sub: DataKafe.instance.adaDataContoh
                    ? 'Ulasan contoh sedang tampil. Tekan untuk menghapus semuanya.'
                    : 'Isi ulasan contoh (berlabel "Contoh") di tiap menu untuk presentasi',
                onTap: () async {
                  final hapus = DataKafe.instance.adaDataContoh;
                  final ok = await konfirmasi(
                    context,
                    hapus ? 'Hapus ulasan contoh?' : 'Isi data contoh?',
                    hapus
                        ? 'Semua ulasan berlabel "Contoh" akan dihapus. Ulasan asli pembeli tetap aman.'
                        : 'Setiap menu akan diberi 3–6 ulasan contoh berlabel "Contoh". Bisa dihapus lagi kapan saja.',
                    ya: hapus ? 'Hapus' : 'Isi sekarang',
                  );
                  if (!ok) return;
                  try {
                    hapus ? await DataKafe.instance.hapusDataContoh() : await DataKafe.instance.isiDataContoh();
                    if (context.mounted) {
                      tampilkanPesan(context, hapus ? 'Ulasan contoh dihapus' : 'Data contoh terisi ⭐');
                    }
                  } catch (e) {
                    if (context.mounted) tampilkanPesan(context, 'Gagal: $e');
                  }
                },
              ),
              _Menu(
                ikon: Icons.manage_accounts_outlined,
                judul: 'Kelola akun',
                sub: 'Jadikan admin, pembeli, atau nonaktif',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KelolaAkunPage())),
              ),
            ]),
          ],
        );
      },
    );
  }

  void _profil(BuildContext context, Pengaturan p) {
    final nama = TextEditingController(text: p.namaKafe);
    final wa = TextEditingController(text: p.waUsaha);
    final alamat = TextEditingController(text: p.alamat);
    final jamBuka = TextEditingController(text: p.jamBuka);
    final ongkir = TextEditingController(text: '${p.ongkir}');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Profil kafe', style: Huruf.judul(24)),
            const SizedBox(height: 14),
            _kolom(nama, 'Nama kafe'),
            _kolom(wa, 'Nomor WhatsApp kafe (contoh 081234567890)', angka: true),
            _kolom(alamat, 'Alamat'),
            _kolom(jamBuka, 'Jam buka (contoh 07.00 – 21.00)'),
            _kolom(ongkir, 'Ongkir antar (Rp)', angka: true),
            const SizedBox(height: 6),
            TombolUtama(
              teks: 'Simpan',
              panah: false,
              onPressed: () {
                if (nama.text.trim().isEmpty) return;
                if (wa.text.trim().isNotEmpty && !nomorWaBenar(wa.text)) {
                  tampilkanPesan(context, 'Nomor WhatsApp belum benar, contoh 081234567890');
                  return;
                }
                DataKafe.instance.simpanPengaturan(p.salin(
                  namaKafe: nama.text.trim(),
                  waUsaha: wa.text.trim(),
                  alamat: alamat.text.trim(),
                  jamBuka: jamBuka.text.trim(),
                  ongkir: int.tryParse(ongkir.text) ?? p.ongkir,
                ));
                Navigator.pop(ctx);
                tampilkanPesan(context, 'Profil kafe disimpan');
              },
            ),
          ]),
        ),
      ),
    );
  }

  Widget _kolom(TextEditingController c, String label, {bool angka = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          keyboardType: angka ? TextInputType.phone : TextInputType.text,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        ),
      );

  void _voucher(BuildContext context, Pengaturan p) {
    final baris = [
      for (final x in p.daftarPromo)
        (
          TextEditingController(text: x.kode),
          TextEditingController(text: '${x.persen}'),
          TextEditingController(text: x.minimal > 0 ? '${x.minimal}' : ''),
        ),
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLokal) => Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Voucher promo', style: Huruf.judul(24)),
              Text('Tampil di Beranda & keranjang pembeli.', style: Huruf.isi(13, warna: Warna.abu)),
              const SizedBox(height: 14),
              for (var i = 0; i < baris.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(children: [
                    Row(children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: baris[i].$1,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(labelText: 'Kode', border: OutlineInputBorder(), isDense: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: baris[i].$2,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                              labelText: 'Diskon', suffixText: '%', border: OutlineInputBorder(), isDense: true),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setLokal(() => baris.removeAt(i)),
                        icon: Icon(Icons.delete_outline, color: Warna.merah),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    TextField(
                      controller: baris[i].$3,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                          labelText: 'Minimal belanja (kosongkan kalau tanpa minimal)',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(),
                          isDense: true),
                    ),
                  ]),
                ),
              TextButton.icon(
                onPressed: () => setLokal(() =>
                    baris.add((TextEditingController(), TextEditingController(text: '10'), TextEditingController()))),
                icon: Icon(Icons.add, color: Warna.kopi),
                label: Text('Tambah voucher', style: Huruf.isi(14, warna: Warna.kopi)),
              ),
              const SizedBox(height: 8),
              TombolUtama(
                teks: 'Simpan',
                panah: false,
                onPressed: () {
                  final promo = [
                    for (final b in baris)
                      if (b.$1.text.trim().isNotEmpty)
                        Promo(
                          b.$1.text.trim().toUpperCase().replaceAll(' ', ''),
                          (int.tryParse(b.$2.text) ?? 10).clamp(1, 90).toInt(),
                          minimal: int.tryParse(b.$3.text) ?? 0,
                        ),
                  ];
                  DataKafe.instance.simpanPengaturan(p.salin(daftarPromo: promo));
                  Navigator.pop(ctx);
                  tampilkanPesan(context, 'Voucher disimpan');
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Grup extends StatelessWidget {
  final List<Widget> children;
  const _Grup({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(20),
          boxShadow: bayangLembut,
        ),
        child: Column(children: children),
      );
}

class _Menu extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String sub;
  final VoidCallback onTap;
  const _Menu({required this.ikon, required this.judul, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Icon(ikon, color: Warna.kopi),
        title: Text(judul, style: Huruf.isi(15, tebal: FontWeight.w600)),
        subtitle: Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: Huruf.isi(12.5, warna: Warna.abu)),
        trailing: Icon(Icons.chevron_right_rounded, color: Warna.abu),
      );
}

/// Daftar semua akun Butter & Bean + ubah perannya.
class KelolaAkunPage extends StatelessWidget {
  const KelolaAkunPage({super.key});

  @override
  Widget build(BuildContext context) {
    final saya = AuthService.instance.akun?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola akun')),
      body: Aliran<List<Akun>>(
        buat: AuthService.instance.semuaAkun,
        builder: (context, daftar) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final a in daftar)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                decoration: BoxDecoration(
                  color: Warna.kartu,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: bayangLembut,
                ),
                child: Row(children: [
                  CircleAvatar(
                    backgroundColor: a.admin ? Warna.kopi : Warna.kopiMuda,
                    child: Text(a.inisial,
                        style: Huruf.isi(15, tebal: FontWeight.w700, warna: a.admin ? Colors.white : Warna.kopi)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.nama, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                      Text('${a.email} · ${a.poin} poin', style: Huruf.isi(12, warna: Warna.abu)),
                    ]),
                  ),
                  if (a.uid == saya)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text('Kamu', style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.kopi)),
                    )
                  else
                    DropdownButton<String>(
                      value: Peran.bisaDipilih.contains(a.peran) ? a.peran : Peran.pembeli,
                      underline: const SizedBox(),
                      items: [
                        for (final r in Peran.bisaDipilih)
                          DropdownMenuItem(value: r, child: Text(Peran.label(r), style: Huruf.isi(13.5))),
                      ],
                      onChanged: (r) async {
                        if (r == null || r == a.peran) return;
                        if (r == Peran.admin &&
                            !await konfirmasi(context, 'Jadikan admin?',
                                '${a.nama} akan bisa mengubah menu, pesanan, dan akun.',
                                ya: 'Jadikan admin')) {
                          return;
                        }
                        try {
                          await AuthService.instance.ubahPeran(a, r);
                        } catch (e) {
                          if (context.mounted) tampilkanPesan(context, 'Gagal: $e');
                        }
                      },
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}
