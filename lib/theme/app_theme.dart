import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =====================================================================
//  TEMA BUTTER & BEAN
//  Tema CERAH: putih bersih, oranye karamel, & pastel. Semua warna & huruf ada di sini.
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
  static Color get kopi => _p(0xFFEC7A2C, 0xFFFFA45C);
  static Color get kopiTerang => _p(0xFFFFA24F, 0xFFFFC08A);
  static Color get kopiTua => _p(0xFFD65F1C, 0xFF2A1B14);
  static Color get kopiMuda => _p(0xFFFFEBDA, 0xFF3A2A21);
  static Color get kopiPilih => _p(0xFFFFF4EA, 0xFF33251D);

  /// Aksen karamel (tombol promo, label harga).
  static Color get karamel => _p(0xFFF28C38, 0xFFFFA45C);
  static Color get karamelMuda => _p(0xFFFFF1E2, 0xFF3D2B1D);

  // ---------- Latar, kartu, teks ----------
  static Color get krem => _p(0xFFFFFCF8, 0xFF16100C);
  static Color get kartu => _p(0xFFFFFFFF, 0xFF221813);
  static Color get garis => _p(0xFFF7E8DA, 0xFF3A2C24);
  static Color get teks => _p(0xFF3B2418, 0xFFF4EAE2);
  static Color get judul => _p(0xFF3B2418, 0xFFFFF8F0);
  static Color get abu => _p(0xFF9C8274, 0xFFB8A396);
  static Color get samar => _p(0xFFB9A99D, 0xFF7A6A5F);
  static Color get abuMuda => _p(0xFFFFF6EE, 0xFF2A201A);

  // ---------- Warna pendukung ----------
  static Color get sukses => _p(0xFF22A06B, 0xFF7FD3A0);
  static Color get suksesMuda => _p(0xFFDDF6EA, 0xFF1C3326);
  static Color get emas => _p(0xFFF5B400, 0xFFF2C25A);
  static Color get kuningMuda => _p(0xFFFFF4CC, 0xFF332B18);
  static Color get merah => _p(0xFFC94A3F, 0xFFFF8A80);
  static Color get merahMuda => _p(0xFFFCEAE7, 0xFF3A2120);
  static Color get biru => _p(0xFF3D6FB8, 0xFF8DB8F5);
  static Color get biruMuda => _p(0xFFE7EEF9, 0xFF1A2A3D);
  static Color get ungu => _p(0xFF8A5BB0, 0xFFC4A0E8);
  static Color get unguMuda => _p(0xFFF1EAFE, 0xFF2A2338);

  /// Pastel ceria untuk gelembung kategori & hiasan.
  static List<Color> get pastel => _g
      ? const [Color(0xFF3D2B1D), Color(0xFF1C3326), Color(0xFF332B18), Color(0xFF3A2129), Color(0xFF2A2338)]
      : const [Color(0xFFFFE3CC), Color(0xFFD9F5E8), Color(0xFFFFF1C2), Color(0xFFFDE2EC), Color(0xFFEAE4FF)];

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
        'selesai' => ungu,
        'batal' => merah,
        _ => abu,
      };

  static Color statusMuda(String s) => switch (s) {
        'baru' => karamelMuda,
        'disiapkan' => biruMuda,
        'siap' => suksesMuda,
        'diantar' => kuningMuda,
        'selesai' => unguMuda,
        'batal' => merahMuda,
        _ => abuMuda,
      };
}

class Huruf {
  /// Judul: huruf serif Playfair yang elegan khas kafe.
  static TextStyle judul(double ukuran, {Color? warna}) => TextStyle(
        fontFamily: 'Playfair',
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)],
        fontSize: ukuran * 0.92,
        letterSpacing: -0.2,
        color: warna ?? Warna.judul,
        height: 1.15,
      );

  /// Serif besar untuk logo, angka, & banner.
  static TextStyle serif(double ukuran, {Color? warna, bool miring = false}) => TextStyle(
        fontFamily: 'Playfair',
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
        fontStyle: miring ? FontStyle.italic : FontStyle.normal,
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
        fontFamily: 'Poppins',
        fontSize: ukuran * 0.94, // Poppins sedikit lebih lebar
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
    fontFamily: 'Poppins',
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
      labelStyle: TextStyle(color: Warna.teks, fontFamily: 'Poppins'),
    ),
  );
}

/// Bayangan lembut untuk kartu (pengganti garis tepi).
List<BoxShadow> get bayangLembut => [
      BoxShadow(
        color: Tema.instance.gelap ? const Color(0x55000000) : const Color(0x1FF28C38),
        blurRadius: 22,
        offset: const Offset(0, 8),
      ),
    ];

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
