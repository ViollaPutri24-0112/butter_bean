import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/pesanan.dart';
import '../services/data_kafe.dart';
import '../services/peta_service.dart';
import '../theme/app_theme.dart';

// =====================================================================
//  PETA PENGANTARAN ASLI
//  Peta OpenStreetMap + rute jalan sungguhan dari kafe ke rumah pembeli.
//  Motor kurir bergerak di rute itu sesuai lama perjalanan sejak
//  pesanan diambil (simulasi, belum memakai GPS kurir).
// =====================================================================

class PetaAsli extends StatefulWidget {
  final Pesanan p;
  final String label;
  final double tinggi;
  const PetaAsli({super.key, required this.p, required this.label, this.tinggi = 230});

  @override
  State<PetaAsli> createState() => _PetaAsliState();
}

class _Data {
  final LatLng kafe;
  final LatLng? rumah;
  final Rute? rute;
  const _Data(this.kafe, this.rumah, this.rute);
}

class _PetaAsliState extends State<PetaAsli> with SingleTickerProviderStateMixin {
  late Future<_Data> _data = _muat();
  late final AnimationController _detik =
      AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();

  @override
  void didUpdateWidget(PetaAsli lama) {
    super.didUpdateWidget(lama);
    if (lama.p.alamat != widget.p.alamat) _data = _muat();
  }

  @override
  void dispose() {
    _detik.dispose();
    super.dispose();
  }

  Future<_Data> _muat() async {
    final peta = PetaService.instance;
    final kafe = await peta.cari(DataKafe.instance.pengaturan.alamat) ?? PetaService.pusatPadang;
    final rumah = await peta.cari(widget.p.alamat);
    final rute = rumah == null ? null : await peta.rute(kafe, rumah);
    return _Data(kafe, rumah, rute);
  }

  /// 0 = masih di kafe, 1 = sudah sampai.
  double _kemajuan(Rute r) {
    final p = widget.p;
    if (p.status == StatusPesanan.selesai) return 1;
    if (p.status != StatusPesanan.diantar) return 0;
    final mulai = p.diambilPada;
    if (mulai == null) return 0.1;
    final durasi = math.max(r.detik * 1.2, 300.0);
    final jalan = DateTime.now().difference(mulai).inMilliseconds / 1000;
    return (jalan / durasi).clamp(0.0, 0.97);
  }

  LatLng _titikPada(List<LatLng> t, double f) {
    const jarak = Distance();
    final potong = <double>[];
    var total = 0.0;
    for (var i = 1; i < t.length; i++) {
      final d = jarak.as(LengthUnit.Meter, t[i - 1], t[i]);
      potong.add(d);
      total += d;
    }
    var sisa = total * f;
    for (var i = 0; i < potong.length; i++) {
      if (sisa <= potong[i] || i == potong.length - 1) {
        final k = potong[i] == 0 ? 0.0 : (sisa / potong[i]).clamp(0.0, 1.0);
        final a = t[i], b = t[i + 1];
        return LatLng(a.latitude + (b.latitude - a.latitude) * k, a.longitude + (b.longitude - a.longitude) * k);
      }
      sisa -= potong[i];
    }
    return t.last;
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: widget.tinggi,
          decoration: BoxDecoration(color: Warna.abuMuda, boxShadow: bayangLembut),
          child: FutureBuilder<_Data>(
            future: _data,
            builder: (context, snap) {
              if (!snap.hasData) {
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 10),
                    Text('Memuat peta...', style: Huruf.isi(13, warna: Warna.abu)),
                  ]),
                );
              }
              final d = snap.data!;
              final rute = d.rute;
              final titik = rute?.titik ?? [d.kafe];
              return Stack(children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: d.kafe,
                    initialZoom: 15,
                    initialCameraFit: titik.length > 1
                        ? CameraFit.bounds(
                            bounds: LatLngBounds.fromPoints(titik),
                            padding: const EdgeInsets.fromLTRB(40, 70, 40, 40),
                          )
                        : null,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.butterbean.butter_bean',
                    ),
                    if (titik.length > 1)
                      PolylineLayer(polylines: [
                        Polyline(points: titik, strokeWidth: 9, color: const Color(0x55F28C38)),
                        Polyline(points: titik, strokeWidth: 4.5, color: Warna.karamel),
                      ]),
                    AnimatedBuilder(
                      animation: _detik,
                      builder: (context, _) {
                        final motor = rute != null && titik.length > 1 ? _titikPada(titik, _kemajuan(rute)) : d.kafe;
                        return MarkerLayer(markers: [
                          Marker(
                            point: d.kafe,
                            width: 38,
                            height: 38,
                            child: _Penanda(Icons.storefront_rounded, const Color(0xFF7B4A2E)),
                          ),
                          if (d.rumah != null)
                            Marker(
                              point: d.rumah!,
                              width: 38,
                              height: 38,
                              child: _Penanda(Icons.home_rounded, Warna.sukses),
                            ),
                          if (d.rumah != null)
                            Marker(
                              point: motor,
                              width: 46,
                              height: 46,
                              child: _Penanda(Icons.delivery_dining_rounded, Warna.karamel, besar: true),
                            ),
                        ]);
                      },
                    ),
                  ],
                ),
                // Label atas
                Positioned(
                  left: 12,
                  top: 12,
                  right: 12,
                  child: Wrap(spacing: 6, runSpacing: 6, children: [
                    _Chip(widget.label, warna: Warna.karamel, teks: Colors.white),
                    if (rute != null) _Chip(rute.ringkas),
                  ]),
                ),
                if (d.rumah == null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 28,
                    child: _Chip('Alamat pembeli belum ketemu di peta. Tulis lebih lengkap, misal nama jalan & kelurahan.'),
                  ),
                // Wajib: sumber peta
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: const Color(0xCCFFFFFF),
                    child: const Text('© OpenStreetMap', style: TextStyle(fontSize: 10, color: Color(0xFF555555))),
                  ),
                ),
              ]);
            },
          ),
        ),
      );
}

class _Penanda extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final bool besar;
  const _Penanda(this.ikon, this.warna, {this.besar = false});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: warna,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Icon(ikon, color: Colors.white, size: besar ? 24 : 19),
      );
}

class _Chip extends StatelessWidget {
  final String isi;
  final Color? warna;
  final Color? teks;
  const _Chip(this.isi, {this.warna, this.teks});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: warna ?? Warna.kartu,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: Text(isi, style: Huruf.isi(12, tebal: FontWeight.w700, warna: teks ?? Warna.judul)),
      );
}
