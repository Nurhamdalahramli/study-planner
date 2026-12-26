import 'package:flutter/material.dart';

class NavyColors {
  static const Color midnightNavy = Color(0xFF0B192C);
  static const Color deepNavy = Color(0xFF13294B);
  static const Color royalNavy = Color(0xFF1E3E62);
  static const Color slateBlue = Color(0xFF335C81);
  static const Color mistBlue = Color(0xFFDCE6F2);
  static const Color iceSurface = Color(0xFFF3F6FB);
  static const Color darkCanvas = Color(0xFF07111F);
  static const Color darkCard = Color(0xFF10223A);
  static const Color amberGold = Color(0xFFE5A93C);
  static const Color coralAlert = Color(0xFFD9534F);
  static const Color emeraldDone = Color(0xFF2E9E6B);
}

class NavyTheme {
  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: NavyColors.deepNavy,
      brightness: Brightness.light,
      primary: NavyColors.deepNavy,
      onPrimary: Colors.white,
      secondary: NavyColors.amberGold,
      onSecondary: NavyColors.midnightNavy,
      surface: Colors.white,
      onSurface: NavyColors.midnightNavy,
      error: NavyColors.coralAlert,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: NavyColors.iceSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: NavyColors.midnightNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: NavyColors.mistBlue, width: 1),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: NavyColors.deepNavy,
        foregroundColor: Colors.white,
        shape: StadiumBorder(),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: NavyColors.deepNavy,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        side: const BorderSide(color: NavyColors.mistBlue),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NavyColors.mistBlue),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NavyColors.mistBlue),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NavyColors.deepNavy, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: NavyColors.deepNavy.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? NavyColors.deepNavy : NavyColors.slateBlue,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? NavyColors.deepNavy : NavyColors.slateBlue,
          );
        }),
      ),
    );
  }

  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: NavyColors.royalNavy,
      brightness: Brightness.dark,
      primary: const Color(0xFF6FA3E8),
      onPrimary: NavyColors.midnightNavy,
      secondary: NavyColors.amberGold,
      onSecondary: NavyColors.midnightNavy,
      surface: NavyColors.darkCard,
      onSurface: const Color(0xFFEAF0F8),
      error: const Color(0xFFFF7B77),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: NavyColors.darkCanvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: NavyColors.midnightNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: NavyColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: NavyColors.slateBlue.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: NavyColors.amberGold,
        foregroundColor: NavyColors.midnightNavy,
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NavyColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: NavyColors.slateBlue.withValues(alpha: 0.4),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: NavyColors.slateBlue.withValues(alpha: 0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NavyColors.amberGold, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: NavyColors.midnightNavy,
        indicatorColor: NavyColors.amberGold.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? NavyColors.amberGold : const Color(0xFF9BB2CE),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? NavyColors.amberGold : const Color(0xFF9BB2CE),
          );
        }),
      ),
    );
  }
}
