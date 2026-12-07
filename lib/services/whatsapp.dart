import 'package:url_launcher/url_launcher.dart';

import '../models/pesanan.dart';
import '../theme/app_theme.dart' show rupiah;

// =====================================================================
//  WHATSAPP: membuka WhatsApp asli lewat tautan wa.me
// =====================================================================

/// 0812-3456-7890 / +62 812... / 812...  ->  6281234567890
String nomorInternasional(String wa) {
  var n = wa.replaceAll(RegExp(r'[^0-9]'), '');
  if (n.startsWith('0')) n = '62${n.substring(1)}';
  if (n.startsWith('8')) n = '62$n';
  return n;
}

bool nomorWaBenar(String wa) {
  final n = nomorInternasional(wa);
  return n.length >= 10 && n.length <= 15;
}

Future<void> kirimWa(String wa, String pesan) async {
  final n = nomorInternasional(wa);
  if (n.isEmpty) return;
  final uri = Uri.parse('https://wa.me/$n?text=${Uri.encodeComponent(pesan)}');
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Ringkasan pesanan untuk dikirim lewat WhatsApp.
String teksPesanan(Pesanan p, String namaKafe) {
  final b = StringBuffer()
    ..writeln('*$namaKafe*')
    ..writeln('Pesanan ${p.kode} · ${p.labelStatus}')
    ..writeln();
  for (final i in p.items) {
    b.writeln('${i.jumlah}x ${i.nama}${i.pilihan.isEmpty ? '' : ' (${i.pilihan})'} = ${rupiah(i.subtotal)}');
  }
  b.writeln();
  if (p.diskon > 0) b.writeln('Voucher ${p.promoKode} = -${rupiah(p.diskon)}');
  if (p.potonganPoin > 0) b.writeln('Tukar poin = -${rupiah(p.potonganPoin)}');
  if (p.ongkir > 0) b.writeln('Ongkir = ${rupiah(p.ongkir)}');
  b
    ..writeln('*Total ${rupiah(p.total)}*')
    ..writeln(p.lunas ? 'Status bayar: LUNAS' : 'Pembayaran: ${p.metode}');
  return b.toString();
}
