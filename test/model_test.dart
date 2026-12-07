import 'package:butter_bean/models/pengaturan.dart';
import 'package:butter_bean/models/pesanan.dart';
import 'package:butter_bean/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rupiah', () {
    expect(rupiah(28000), 'Rp28.000');
    expect(rupiah(1500000), 'Rp1.500.000');
  });

  test('total pesanan dengan voucher, poin, dan ongkir', () {
    final p = Pesanan(
      id: 'x',
      nomor: 7,
      uid: 'u',
      nama: 'Vio',
      wa: '',
      cara: CaraAmbil.antar,
      ongkir: 8000,
      diskonPersen: 10,
      potonganPoin: 5000,
      dibuat: DateTime(2026, 12, 7),
      items: const [
        ItemPesanan(menuId: 'a', nama: 'Latte', gambar: 'kopi_panas', harga: 30000, jumlah: 2),
      ],
    );
    expect(p.subtotal, 60000);
    expect(p.diskon, 6000);
    expect(p.total, 57000);
    expect(p.kode, '#BB0007');
    expect(p.poinDidapat, 57);
  });

  test('voucher minimal belanja', () {
    const v = Promo('BUTTER20', 20, minimal: 50000);
    expect(v.bisaDipakai(40000), false);
    expect(v.bisaDipakai(50000), true);
  });

  test('kategori metode bayar', () {
    expect(MetodeBayar.kategori('Transfer BCA'), MetodeBayar.transfer);
    expect(MetodeBayar.kategori('E-wallet DANA'), MetodeBayar.ewallet);
    expect(MetodeBayar.kategori('Tunai'), MetodeBayar.tunai);
  });
}
