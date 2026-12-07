import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =====================================================================
//  TEMA BUTTER & BEAN
//  Warna cokelat kopi + krem roti. Semua warna & huruf ada di sini.
//  Mau ganti warna? Cukup ubah kode warnanya di kelas Warna.
// =====================================================================

/// Tema terang / gelap. Pilihan disimpan di HP.
class Tema extends ChangeNotifier {
  Tema._();
  static final Tema instance = Tema._();

  bool gelap = false;

  Future<void> muat() async {
    try {
      final p = await SharedPreferences.getInstance();
      gelap = p.getBool('bbTemaGelap') ?? false;
    } catch (_) {}
  }

  Future<void> ganti() async {
    gelap = !gelap;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('bbTemaGelap', gelap);
    } catch (_) {}
  }
}

/// Semua warna aplikasi. Otomatis berganti saat mode gelap aktif.
class Warna {
  static bool get _g => Tema.instance.gelap;
  static Color _p(int terang, int gelap) => Color(_g ? gelap : terang);

  // ---------- Warna utama: cokelat kopi ----------
  static Color get kopi => _p(0xFF5B3A29, 0xFFD9A77A);
  static Color get kopiTerang => _p(0xFF8B5E3C, 0xFFE6BB93);
  static Color get kopiTua => _p(0xFF3B2418, 0xFF2A1B14);
  static Color get kopiMuda => _p(0xFFF3E7DC, 0xFF3A2A21);
  static Color get kopiPilih => _p(0xFFF8EFE7, 0xFF33251D);

  /// Aksen karamel (tombol promo, label harga).
  static Color get karamel => _p(0xFFC8834A, 0xFFE3A36C);
  static Color get karamelMuda => _p(0xFFFBEEDF, 0xFF3D2B1D);

  // ---------- Latar, kartu, teks ----------
  static Color get krem => _p(0xFFFAF6F1, 0xFF16100C);
  static Color get kartu => _p(0xFFFFFFFF, 0xFF221813);
  static Color get garis => _p(0xFFEDE3D9, 0xFF3A2C24);
  static Color get teks => _p(0xFF2B1D16, 0xFFF4EAE2);
  static Color get judul => _p(0xFF24160F, 0xFFFFF8F0);
  static Color get abu => _p(0xFF8A776B, 0xFFB8A396);
  static Color get samar => _p(0xFFB9A99D, 0xFF7A6A5F);
  static Color get abuMuda => _p(0xFFF3EDE7, 0xFF2A201A);

  // ---------- Warna pendukung ----------
  static Color get sukses => _p(0xFF3E8E5E, 0xFF7FD3A0);
  static Color get suksesMuda => _p(0xFFE4F3EA, 0xFF1C3326);
  static Color get emas => _p(0xFFD9A23A, 0xFFF2C25A);
  static Color get kuningMuda => _p(0xFFFFF5DD, 0xFF332B18);
  static Color get merah => _p(0xFFC94A3F, 0xFFFF8A80);
  static Color get merahMuda => _p(0xFFFCEAE7, 0xFF3A2120);
  static Color get biru => _p(0xFF3D6FB8, 0xFF8DB8F5);
  static Color get biruMuda => _p(0xFFE7EEF9, 0xFF1A2A3D);
  static Color get ungu => _p(0xFF8A5BB0, 0xFFC4A0E8);
  static Color get unguMuda => _p(0xFFF3ECF8, 0xFF2A2338);

  // ---------- Nama lama (dipakai komponen yang dibawa dari KILAP) ----------
  static Color get hijau => kopi;
  static Color get hijauTerang => kopiTerang;
  static Color get hijauTua => kopiTua;
  static Color get hijauMuda => kopiMuda;
  static Color get hijauPilih => kopiPilih;
  static Color get hijauLembut => kopiMuda;
  static Color get oranye => karamel;
  static Color get oranyeMuda => karamelMuda;
  static Color get beige => kopiMuda;
  static Color get bannerA => kopiMuda;
  static Color get bannerB => karamelMuda;

  /// Warna tiap status pesanan.
  static Color status(String s) => switch (s) {
        'baru' => karamel,
        'disiapkan' => biru,
        'siap' => sukses,
        'diantar' => emas,
        'selesai' => kopi,
        'batal' => merah,
        _ => abu,
      };

  static Color statusMuda(String s) => switch (s) {
        'baru' => karamelMuda,
        'disiapkan' => biruMuda,
        'siap' => suksesMuda,
        'diantar' => kuningMuda,
        'selesai' => kopiMuda,
        'batal' => merahMuda,
        _ => abuMuda,
      };
}

class Huruf {
  /// Judul tebal (sans-serif).
  static TextStyle judul(double ukuran, {Color? warna}) => TextStyle(
        fontFamily: 'Jakarta',
        fontWeight: FontWeight.w700,
        fontSize: ukuran * 0.9,
        letterSpacing: -0.4,
        color: warna ?? Warna.judul,
        height: 1.15,
      );

  /// Huruf serif elegan (logo, judul besar, banner).
  static TextStyle serif(double ukuran, {Color? warna}) => TextStyle(
        fontFamily: 'DMSerif',
        fontSize: ukuran,
        color: warna ?? Warna.kopi,
        height: 1.1,
      );

  /// Huruf isi untuk teks biasa, tombol, dan label.
  static TextStyle isi(
    double ukuran, {
    FontWeight tebal = FontWeight.w400,
    Color? warna,
    double? tinggi,
  }) =>
      TextStyle(
        fontFamily: 'Jakarta',
        fontSize: ukuran,
        fontWeight: tebal,
        color: warna ?? Warna.teks,
        height: tinggi,
      );
}

ThemeData temaKafe() {
  final gelap = Tema.instance.gelap;
  const transisi = PageTransitionsTheme(builders: {
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.windows: ZoomPageTransitionsBuilder(),
    TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.linux: ZoomPageTransitionsBuilder(),
  });
  return ThemeData(
    useMaterial3: true,
    brightness: gelap ? Brightness.dark : Brightness.light,
    fontFamily: 'Jakarta',
    scaffoldBackgroundColor: Warna.krem,
    canvasColor: Warna.krem,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Warna.kopi,
      brightness: gelap ? Brightness.dark : Brightness.light,
      primary: Warna.kopi,
      surface: Warna.kartu,
      onSurface: Warna.teks,
    ),
    pageTransitionsTheme: transisi,
    splashFactory: InkRipple.splashFactory,
    dividerColor: Warna.garis,
    iconTheme: IconThemeData(color: Warna.teks),
    appBarTheme: AppBarTheme(
      backgroundColor: Warna.krem,
      surfaceTintColor: Warna.krem,
      foregroundColor: Warna.teks,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: Huruf.isi(17, tebal: FontWeight.w700),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: gelap ? Warna.kopiTerang : Warna.kopiTua,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Warna.kartu,
      surfaceTintColor: Warna.kartu,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TextStyle(color: Warna.abu),
      hintStyle: TextStyle(color: Warna.samar),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Warna.kartu,
      side: BorderSide(color: Warna.garis),
      labelStyle: TextStyle(color: Warna.teks, fontFamily: 'Jakarta'),
    ),
  );
}

/// 42000 -> "Rp42.000"
String rupiah(int angka) {
  final negatif = angka < 0;
  final s = angka.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${negatif ? '-' : ''}Rp$b';
}

/// Sapaan sesuai jam: pagi / siang / sore / malam.
String sapaanWaktu([DateTime? w]) {
  final j = (w ?? DateTime.now()).hour;
  if (j < 11) return 'Selamat pagi';
  if (j < 15) return 'Selamat siang';
  if (j < 18) return 'Selamat sore';
  return 'Selamat malam';
}
