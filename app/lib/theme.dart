import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

class AppColors {
  static const bg = Colors.white;
  static const soft = Color(0xFFF6F7FB);
  static const line = Color(0xFFEEF0F6);
  static const ink = Color(0xFF1D1F2B);
  // ink2 — для любого информационного текста (контраст с белым 5,3:1).
  // ink3 — только для подсказок в полях, неактивных значков и необязательных деталей (3,4:1).
  static const ink2 = Color(0xFF666B80);
  static const ink3 = Color(0xFF858AA0);
  static const pri = Color(0xFF6259F2);
  static const priLight = Color(0xFFECEBFF);
  static const orange = Color(0xFFE8650A);
  static const success = Color(0xFF12A15F);
  static const successBg = Color(0xFFE3F7EC);
  static const danger = Color(0xFFE5484D);
  static const dangerBg = Color(0xFFFFEDEF);
}

/// Отступы: сетка 8, шаг 4. Другие числа в вёрстке не используем.
class Sp {
  static const xs = 4.0, s = 8.0, m = 12.0, l = 16.0, xl = 24.0, xxl = 32.0;
}

/// Скругления: чем больше элемент, тем больше радиус.
class Rd {
  static const s = 8.0, m = 12.0, l = 16.0, xl = 28.0, pill = 100.0;
}

class SportMeta {
  final String name;
  final IconData icon;
  final List<Color> gradient;
  final Color glow;
  final Color color;
  final Color light;
  const SportMeta(
      this.name, this.icon, this.gradient, this.glow, this.color, this.light);

  LinearGradient get g => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradient,
      );
}

const sportMeta = <String, SportMeta>{
  'Футбол': SportMeta('Футбол', Icons.sports_soccer,
      [Color(0xFF7C79F8), Color(0xFF5B54F0)], Color(0x80635CF5),
      Color(0xFF6259F2), Color(0xFFECEBFF)),
  'Теннис': SportMeta('Теннис', Icons.sports_tennis,
      [Color(0xFFEC742A), Color(0xFFDE520A)], Color(0x80FF7A28),
      Color(0xFFFF7A1A), Color(0xFFFFEEDF)),
  'Волейбол': SportMeta('Волейбол', Icons.sports_volleyball,
      [Color(0xFFD48600), Color(0xFFBE6700)], Color(0x8CFFB828),
      Color(0xFFF0A00C), Color(0xFFFFF4D6)),
  'Баскетбол': SportMeta('Баскетбол', Icons.sports_basketball,
      [Color(0xFFEE5C85), Color(0xFFD83B68)], Color(0x73F2557F),
      Color(0xFFEE4D79), Color(0xFFFFE8EF)),
  'Бильярд': SportMeta('Бильярд', Icons.filter_8_rounded,
      [Color(0xFF2FA878), Color(0xFF0F7F58)], Color(0x802FA878),
      Color(0xFF1E8F66), Color(0xFFE1F5EC)),
};

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.pri,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.bg,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
    }),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
}

/// Контраст двух цветов по WCAG (от 1 до 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Затемняет [fg], пока он не станет читаемым на фоне [bg]. Для текста нужно 4,5, для значков 3.
Color readable(Color fg, Color bg, {double min = 4.5}) {
  if (contrast(fg, bg) >= min) return fg;
  final hsl = HSLColor.fromColor(fg);
  var l = hsl.lightness;
  var c = fg;
  while (contrast(c, bg) < min && l > 0.05) {
    l -= 0.02;
    c = hsl.withLightness(l).toColor();
  }
  return c;
}

const fontFamily = 'Manrope';
const fontFallback = ['Segoe UI', 'Roboto', 'Noto Sans', 'Arial'];

TextStyle ts(double size,
        {FontWeight w = FontWeight.w500,
        Color c = AppColors.ink,
        double? ls,
        double? h}) =>
    TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        fontSize: size < 12 ? 12 : size,
        fontWeight: w,
        color: c,
        letterSpacing: ls,
        height: h);
