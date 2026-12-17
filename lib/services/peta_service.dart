import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

// =====================================================================
//  PETA ASLI (OpenStreetMap, gratis, tanpa kunci API)
//  - cari()  : alamat teks -> koordinat (Nominatim)
//  - rute()  : rute jalan sungguhan kafe -> rumah (OSRM)
//  Hasil disimpan sementara supaya tidak meminta ulang ke server.
// =====================================================================

class Rute {
  final List<LatLng> titik;
  final double meter;
  final double detik;
  const Rute(this.titik, this.meter, this.detik);

  String get ringkas {
    final km = meter / 1000;
    final menit = (detik / 60).ceil();
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km · ±$menit menit';
  }
}

class PetaService {
  PetaService._();
  static final PetaService instance = PetaService._();

  /// Dipakai kalau alamat kafe belum diisi / tidak ketemu: Kota Padang.
  static const pusatPadang = LatLng(-0.9471, 100.4172);

  final _koordinat = <String, Future<LatLng?>>{};
  final _rute = <String, Future<Rute>>{};

  Future<LatLng?> cari(String alamat) {
    final kunci = alamat.trim().toLowerCase();
    if (kunci.isEmpty) return Future.value(null);
    return _koordinat.putIfAbsent(kunci, () => _cari(alamat.trim()));
  }

  Future<LatLng?> _cari(String alamat) async {
    final coba = [alamat, if (!alamat.toLowerCase().contains('padang')) '$alamat, Padang'];
    for (final q in coba) {
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'format': 'json',
          'limit': '1',
          'countrycodes': 'id',
          'q': q,
        });
        final r = await http.get(uri, headers: {'Accept-Language': 'id'});
        if (r.statusCode == 200) {
          final d = jsonDecode(r.body) as List;
          if (d.isNotEmpty) {
            final m = d.first as Map<String, dynamic>;
            return LatLng(double.parse('${m['lat']}'), double.parse('${m['lon']}'));
          }
        }
      } catch (_) {}
      // Aturan Nominatim: maksimal 1 permintaan per detik.
      await Future<void>.delayed(const Duration(milliseconds: 1100));
    }
    return null;
  }

  Future<Rute> rute(LatLng a, LatLng b) {
    final kunci = '${a.latitude},${a.longitude};${b.latitude},${b.longitude}';
    return _rute.putIfAbsent(kunci, () => _hitung(a, b));
  }

  Future<Rute> _hitung(LatLng a, LatLng b) async {
    try {
      final uri = Uri.parse('https://router.project-osrm.org/route/v1/driving/'
          '${a.longitude},${a.latitude};${b.longitude},${b.latitude}'
          '?overview=full&geometries=geojson');
      final r = await http.get(uri);
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        final semua = d['routes'] as List?;
        if (semua != null && semua.isNotEmpty) {
          final rt = semua.first as Map<String, dynamic>;
          final geo = rt['geometry'] as Map<String, dynamic>;
          final titik = [
            for (final c in geo['coordinates'] as List)
              LatLng(((c as List)[1] as num).toDouble(), (c[0] as num).toDouble()),
          ];
          if (titik.length > 1) {
            return Rute(titik, (rt['distance'] as num).toDouble(), (rt['duration'] as num).toDouble());
          }
        }
      }
    } catch (_) {}
    // Kalau server rute tidak bisa dihubungi: garis lurus, ±25 km/jam.
    final m = const Distance().as(LengthUnit.Meter, a, b);
    return Rute([a, b], m, m / 7);
  }
}
