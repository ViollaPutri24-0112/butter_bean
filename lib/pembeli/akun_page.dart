import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/data_kafe.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/kartu_menu.dart';
import '../widgets/ui_dasar.dart';
import 'profil_sheet.dart';

// =====================================================================
//  AKUN PEMBELI: profil · favorit · mode gelap · kontak kafe · keluar
// =====================================================================

class AkunPage extends StatelessWidget {
  const AkunPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([AuthService.instance, DataKafe.instance, Tema.instance]),
      builder: (context, _) {
        final a = AuthService.instance.akun;
        final p = DataKafe.instance.pengaturan;
        if (a == null) return const SizedBox();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            // ---------- Kepala ----------
            Muncul(
              child: Container(
                padding: const EdgeInsets.all(20),
                clipBehavior: Clip.antiAlias,
                decoration: gradasiKopi(radius: 24),
                child: Row(children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFFF2C98A),
                    child: Text(a.inisial, style: Huruf.serif(30, warna: const Color(0xFF3B2418))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.nama, style: Huruf.isi(19, tebal: FontWeight.w700, warna: Colors.white)),
                      Text(a.email, style: Huruf.isi(13, warna: const Color(0xFFF2DCC4))),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.stars_rounded, size: 16, color: Color(0xFFF2C98A)),
                        const SizedBox(width: 4),
                        Text('${a.poin} poin',
                            style: Huruf.isi(13, tebal: FontWeight.w700, warna: const Color(0xFFF2C98A))),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            _Grup(children: [
              _Baris(
                ikon: Icons.person_outline,
                judul: 'Profil & alamat',
                sub: a.alamat.isEmpty ? 'Lengkapi WhatsApp & alamat' : a.alamat,
                onTap: () => profilSheet(context),
              ),
              _Baris(
                ikon: Icons.favorite_border_rounded,
                judul: 'Menu favorit',
                sub: '${a.favorit.length} menu',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoritPage())),
              ),
              SwitchListTile(
                secondary: Icon(Icons.dark_mode_outlined, color: Warna.kopi),
                title: Text('Mode gelap', style: Huruf.isi(15, tebal: FontWeight.w600)),
                value: Tema.instance.gelap,
                activeTrackColor: Warna.kopi,
                onChanged: (_) => Tema.instance.ganti(),
              ),
            ]),
            const SizedBox(height: 14),
            _Grup(children: [
              _Baris(
                ikon: Icons.storefront_outlined,
                judul: p.namaKafe,
                sub: [
                  'Buka ${p.jamBuka}',
                  if (p.alamat.isNotEmpty) p.alamat,
                ].join(' · '),
              ),
              if (p.waUsaha.isNotEmpty)
                _Baris(
                  ikon: Icons.chat_outlined,
                  judul: 'Chat kafe',
                  sub: 'Lewat WhatsApp',
                  onTap: () => kirimWa(p.waUsaha, 'Halo ${p.namaKafe}, saya mau bertanya.'),
                ),
            ]),
            const SizedBox(height: 14),
            _Grup(children: [
              _Baris(
                ikon: Icons.logout_rounded,
                judul: 'Keluar',
                warna: Warna.merah,
                onTap: () async {
                  if (await konfirmasi(context, 'Keluar?', 'Kamu bisa masuk lagi kapan saja.', ya: 'Keluar')) {
                    AuthService.instance.keluar();
                  }
                },
              ),
            ]),
          ],
        );
      },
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
          border: Border.all(color: Warna.garis),
        ),
        child: Column(children: children),
      );
}

class _Baris extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String? sub;
  final VoidCallback? onTap;
  final Color? warna;
  const _Baris({required this.ikon, required this.judul, this.sub, this.onTap, this.warna});

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Icon(ikon, color: warna ?? Warna.kopi),
        title: Text(judul, style: Huruf.isi(15, tebal: FontWeight.w600, warna: warna)),
        subtitle: sub == null || sub!.isEmpty
            ? null
            : Text(sub!, maxLines: 2, overflow: TextOverflow.ellipsis, style: Huruf.isi(12.5, warna: Warna.abu)),
        trailing: onTap == null ? null : Icon(Icons.chevron_right_rounded, color: Warna.abu),
      );
}

class FavoritPage extends StatelessWidget {
  const FavoritPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Menu favorit')),
        body: ListenableBuilder(
          listenable: Listenable.merge([AuthService.instance, DataKafe.instance]),
          builder: (context, _) {
            final fav = AuthService.instance.akun?.favorit ?? const [];
            final daftar = DataKafe.instance.menu.where((m) => fav.contains(m.id)).toList();
            if (daftar.isEmpty) {
              return const PesanKosong('Belum ada favorit.\nKetuk ♡ pada menu yang kamu suka.',
                  ikon: Icons.favorite_border_rounded);
            }
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [for (final m in daftar) BarisMenu(m)],
            );
          },
        ),
      );
}
