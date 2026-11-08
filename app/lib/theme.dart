import 'package:flutter/material.dart';

class AppColors {
  static const bg = Colors.white;
  static const soft = Color(0xFFF6F7FB);
  static const line = Color(0xFFEEF0F6);
  static const ink = Color(0xFF1D1F2B);
  static const ink2 = Color(0xFF8A8FA3);
  static const ink3 = Color(0xFFC3C7D6);
  static const pri = Color(0xFF6259F2);
  static const priLight = Color(0xFFECEBFF);
  static const orange = Color(0xFFFF8A2A);
  static const success = Color(0xFF12A15F);
  static const successBg = Color(0xFFE3F7EC);
  static const danger = Color(0xFFE5484D);
  static const dangerBg = Color(0xFFFFEDEF);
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
      [Color(0xFF8B88FF), Color(0xFF5B54F0)], Color(0x80635CF5),
      Color(0xFF6259F2), Color(0xFFECEBFF)),
  'Теннис': SportMeta('Теннис', Icons.sports_tennis,
      [Color(0xFFFFA24A), Color(0xFFFF6B1C)], Color(0x80FF7A28),
      Color(0xFFFF7A1A), Color(0xFFFFEEDF)),
  'Волейбол': SportMeta('Волейбол', Icons.sports_volleyball,
      [Color(0xFFFFC93C), Color(0xFFF29A0A)], Color(0x8CFFB828),
      Color(0xFFF0A00C), Color(0xFFFFF4D6)),
  'Баскетбол': SportMeta('Баскетбол', Icons.sports_basketball,
      [Color(0xFFFF8FB0), Color(0xFFF2557F)], Color(0x73F2557F),
      Color(0xFFEE4D79), Color(0xFFFFE8EF)),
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
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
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
        fontSize: size,
        fontWeight: w,
        color: c,
        letterSpacing: ls,
        height: h);
