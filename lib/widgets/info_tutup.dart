import 'dart:async';

import 'package:flutter/material.dart';

import '../services/data_kafe.dart';
import '../theme/app_theme.dart';

// =====================================================================
//  JAM BUKA KAFE
//  Bar "Kafe sedang tutup" (muncul di luar jam buka atau saat admin
//  menutup sementara). Diperiksa ulang tiap menit.
// =====================================================================

/// Membangun ulang [builder] tiap menit dengan status buka/tutup terbaru.
class StatusBuka extends StatefulWidget {
  final Widget Function(BuildContext context, bool buka) builder;
  const StatusBuka({super.key, required this.builder});

  @override
  State<StatusBuka> createState() => _StatusBukaState();
}

class _StatusBukaState extends State<StatusBuka> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: DataKafe.instance,
        builder: (context, _) => widget.builder(context, DataKafe.instance.pengaturan.bukaSekarang),
      );
}

/// Kotak pemberitahuan kafe tutup. Kosong kalau kafe sedang buka.
class InfoTutup extends StatelessWidget {
  final EdgeInsets padding;
  const InfoTutup({super.key, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) => StatusBuka(
        builder: (context, buka) {
          if (buka) return const SizedBox.shrink();
          final p = DataKafe.instance.pengaturan;
          final lagi = p.tutupSementara
              ? 'Kafe sedang tutup sementara.'
              : p.jamBukaLagi.isEmpty
                  ? 'Kafe sedang tutup.'
                  : 'Buka lagi pukul ${p.jamBukaLagi} (jam buka ${p.jamBuka}).';
          return Padding(
            padding: padding,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Warna.unguMuda,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(children: [
                Icon(Icons.nightlight_round, color: Warna.ungu),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Kafe sedang tutup', style: Huruf.isi(14.5, tebal: FontWeight.w700, warna: Warna.ungu)),
                    const SizedBox(height: 2),
                    Text('$lagi Kamu tetap bisa lihat menu & isi keranjang.',
                        style: Huruf.isi(12.5, tinggi: 1.4)),
                  ]),
                ),
              ]),
            ),
          );
        },
      );
}
