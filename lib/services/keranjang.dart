import 'package:flutter/foundation.dart';

import '../models/pesanan.dart';

// =====================================================================
//  KERANJANG BELANJA (disimpan sementara di aplikasi)
// =====================================================================

class Keranjang extends ChangeNotifier {
  Keranjang._();
  static final Keranjang instance = Keranjang._();

  final List<ItemPesanan> items = [];

  int get jumlah => items.fold(0, (a, i) => a + i.jumlah);
  int get subtotal => items.fold(0, (a, i) => a + i.subtotal);
  bool get kosong => items.isEmpty;

  /// Tambah ke keranjang. Item dengan pilihan sama digabung jumlahnya.
  void tambah(ItemPesanan baru) {
    final i = items.indexWhere((x) => x.kunci == baru.kunci);
    if (i >= 0) {
      items[i] = items[i].dengan(jumlah: items[i].jumlah + baru.jumlah);
    } else {
      items.add(baru);
    }
    notifyListeners();
  }

  void ubahJumlah(int index, int jumlah) {
    if (index < 0 || index >= items.length) return;
    if (jumlah <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].dengan(jumlah: jumlah);
    }
    notifyListeners();
  }

  void kosongkan() {
    items.clear();
    notifyListeners();
  }
}
