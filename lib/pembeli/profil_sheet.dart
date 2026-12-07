import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_dasar.dart';

/// Lembar ubah profil pembeli: nama, WhatsApp, alamat pengantaran.
Future<void> profilSheet(BuildContext context) {
  final a = AuthService.instance.akun!;
  final nama = TextEditingController(text: a.nama);
  final wa = TextEditingController(text: a.wa);
  final alamat = TextEditingController(text: a.alamat);

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profil & alamat', style: Huruf.judul(26)),
            const SizedBox(height: 14),
            KotakInput(ikon: Icons.person_outline, label: 'Nama', petunjuk: 'Nama lengkap', controller: nama),
            const SizedBox(height: 12),
            KotakInput(
              ikon: Icons.chat_outlined,
              label: 'Nomor WhatsApp',
              petunjuk: '08xxxxxxxxxx',
              controller: wa,
              jenisKeyboard: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            KotakInput(
              ikon: Icons.home_outlined,
              label: 'Alamat pengantaran',
              petunjuk: 'Jalan, nomor rumah, patokan',
              controller: alamat,
            ),
            const SizedBox(height: 18),
            TombolUtama(
              teks: 'Simpan',
              panah: false,
              onPressed: () async {
                if (nama.text.trim().length < 2) {
                  tampilkanPesan(context, 'Isi nama');
                  return;
                }
                if (wa.text.trim().isNotEmpty && !nomorWaBenar(wa.text)) {
                  tampilkanPesan(context, 'Nomor WhatsApp belum benar, contoh 081234567890');
                  return;
                }
                Navigator.pop(ctx);
                try {
                  await AuthService.instance.ubahProfil(
                    nama: nama.text,
                    wa: wa.text.replaceAll(RegExp(r'[\s-]'), ''),
                    alamat: alamat.text,
                  );
                  if (context.mounted) tampilkanPesan(context, 'Profil disimpan');
                } catch (e) {
                  if (context.mounted) tampilkanPesan(context, 'Gagal menyimpan: $e');
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}
