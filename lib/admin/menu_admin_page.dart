import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/menu.dart';
import '../services/data_kafe.dart';
import '../theme/app_theme.dart';
import '../widgets/ilustrasi_menu.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  KELOLA MENU (admin)
//  Tambah / ubah / hapus menu, atur harga, tandai habis atau favorit.
// =====================================================================

class MenuAdminPage extends StatefulWidget {
  const MenuAdminPage({super.key});

  @override
  State<MenuAdminPage> createState() => _MenuAdminPageState();
}

class _MenuAdminPageState extends State<MenuAdminPage> {
  String _kategori = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataKafe.instance,
      builder: (context, _) {
        final d = DataKafe.instance;
        final daftar = d.menu.where((m) => _kategori.isEmpty || m.kategori == _kategori).toList();
        return Stack(children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Text('Menu', style: Huruf.judul(30)),
              Text('${d.menu.length} menu · ${d.menu.where((m) => !m.tersedia).length} habis',
                  style: Huruf.isi(13.5, warna: Warna.abu)),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final k in ['', ...Kategori.semua])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(k.isEmpty ? 'Semua' : k),
                          selected: _kategori == k,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _kategori = k),
                          selectedColor: Warna.kopi,
                          backgroundColor: Warna.kartu,
                          shape: const StadiumBorder(),
                          side: BorderSide(color: _kategori == k ? Warna.kopi : Warna.garis),
                          labelStyle: Huruf.isi(13,
                              tebal: FontWeight.w600, warna: _kategori == k ? Colors.white : Warna.teks),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (daftar.isEmpty) const PesanKosong('Belum ada menu.', ikon: Icons.restaurant_menu),
              for (final m in daftar)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Warna.kartu,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: bayangLembut,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                    onTap: () => ubahMenuSheet(context, m),
                    leading: Opacity(
                      opacity: m.tersedia ? 1 : 0.4,
                      child: GambarMenu(m.gambar, foto: m.foto, ukuran: 52, radius: 14),
                    ),
                    title: Row(children: [
                      Flexible(
                        child: Text(m.nama,
                            overflow: TextOverflow.ellipsis, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                      ),
                      if (m.populer) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.local_fire_department_rounded, size: 16, color: Warna.karamel),
                      ],
                    ]),
                    subtitle: Text('${m.kategori} · ${rupiah(m.harga)}${m.tersedia ? '' : ' · HABIS'}',
                        style: Huruf.isi(12.5, warna: m.tersedia ? Warna.abu : Warna.merah)),
                    trailing: Switch(
                      value: m.tersedia,
                      activeTrackColor: Warna.kopi,
                      onChanged: (v) => d.simpanMenu(m.salin(tersedia: v)),
                    ),
                  ),
                ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: FloatingActionButton.extended(
              heroTag: 'tambahMenu',
              onPressed: () => ubahMenuSheet(context, null),
              backgroundColor: Warna.kopi,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah menu'),
            ),
          ),
        ]);
      },
    );
  }
}

/// Lembar tambah / ubah menu.
void ubahMenuSheet(BuildContext context, Menu? lama) {
  final nama = TextEditingController(text: lama?.nama ?? '');
  final harga = TextEditingController(text: lama == null ? '' : '${lama.harga}');
  final deskripsi = TextEditingController(text: lama?.deskripsi ?? '');
  var kategori = lama?.kategori ?? Kategori.kopi;
  var gambar = lama?.gambar ?? Gambar.kopiPanas;
  final foto = TextEditingController(text: lama?.foto ?? '');
  var populer = lama?.populer ?? false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLokal) => Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                GambarMenu(gambar, foto: foto.text, ukuran: 64, radius: 16),
                const SizedBox(width: 12),
                Expanded(child: Text(lama == null ? 'Menu baru' : 'Ubah menu', style: Huruf.judul(24))),
                if (lama != null)
                  IconButton(
                    tooltip: 'Hapus menu',
                    onPressed: () async {
                      if (await konfirmasi(ctx, 'Hapus menu?', '${lama.nama} akan dihapus dari daftar.',
                          ya: 'Hapus')) {
                        DataKafe.instance.hapusMenu(lama);
                        if (ctx.mounted) Navigator.pop(ctx);
                      }
                    },
                    icon: Icon(Icons.delete_outline, color: Warna.merah),
                  ),
              ]),
              const SizedBox(height: 14),
              TextField(
                controller: nama,
                decoration: const InputDecoration(labelText: 'Nama menu', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: harga,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Harga', prefixText: 'Rp ', border: OutlineInputBorder()),
              ),

              const SizedBox(height: 10),
              TextField(
                controller: deskripsi,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Deskripsi singkat', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: foto,
                onChanged: (_) => setLokal(() {}),
                decoration: const InputDecoration(
                  labelText: 'Foto (opsional)',
                  hintText: 'Tempel link foto https://...  atau nama file, misal latte.jpg',
                  helperText: 'Kosongkan kalau mau pakai ilustrasi di bawah',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Text('Kategori', style: Huruf.isi(14, tebal: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final k in Kategori.semua)
                  ChoiceChip(
                    label: Text(k),
                    selected: kategori == k,
                    showCheckmark: false,
                    onSelected: (_) => setLokal(() => kategori = k),
                    selectedColor: Warna.kopi,
                    labelStyle: Huruf.isi(13, tebal: FontWeight.w600, warna: kategori == k ? Colors.white : Warna.teks),
                  ),
              ]),
              const SizedBox(height: 14),
              Text('Ilustrasi (kalau tidak ada foto)', style: Huruf.isi(14, tebal: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final g in Gambar.semua)
                  GestureDetector(
                    onTap: () => setLokal(() => gambar = g),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: gambar == g ? Warna.kopi : Colors.transparent, width: 2.5),
                      ),
                      child: GambarMenu(g, ukuran: 50, radius: 11),
                    ),
                  ),
              ]),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Tampil di "Populer sekarang"', style: Huruf.isi(14.5, tebal: FontWeight.w600)),
                value: populer,
                activeTrackColor: Warna.kopi,
                onChanged: (v) => setLokal(() => populer = v),
              ),
              const SizedBox(height: 6),
              TombolUtama(
                teks: 'Simpan',
                panah: false,
                onPressed: () {
                  final h = int.tryParse(harga.text) ?? 0;
                  if (nama.text.trim().isEmpty || h <= 0) {
                    tampilkanPesan(context, 'Isi nama & harga menu');
                    return;
                  }
                  DataKafe.instance.simpanMenu(Menu(
                    id: lama?.id ?? '',
                    nama: nama.text.trim(),
                    kategori: kategori,
                    harga: h,
                    deskripsi: deskripsi.text.trim(),
                    gambar: gambar,
                    foto: foto.text.trim(),
                    populer: populer,
                    tersedia: lama?.tersedia ?? true,
                    stok: lama?.stok ?? 0,
                  ));
                  Navigator.pop(ctx);
                  tampilkanPesan(context, 'Menu disimpan');
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
