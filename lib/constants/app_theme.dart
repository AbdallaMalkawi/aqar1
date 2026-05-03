import 'package:flutter/material.dart';

// ─── COLORS ───────────────────────────────────────────────────
class AqarColors {
  AqarColors._();

  // Primary
  static const Color primary      = Color(0xFF7A3030); // dark red
  static const Color primaryLight = Color(0xFFB45E35); // lighter red-brown
  static const Color primaryDark  = Color(0xFF5C1E1E); // deeper red

  // Backgrounds
  static const Color background   = Color(0xFFFAF8F5); // off-white cream (light screens)
  static const Color bgDark       = Color(0xFF0F0F0F); // near-black (dark screens)
  static const Color surface      = Color(0xFFFFFFFF); // white card (light)
  static const Color surfaceDark  = Color(0xFF1A1A1A); // dark card
  static const Color surfaceDark2 = Color(0xFF242424); // darker card

  // Text
  static const Color textDark     = Color(0xFF1A1C1C); // primary text on light
  static const Color textLight    = Color(0xFFF0EDE8); // primary text on dark
  static const Color textSub      = Color(0xFF55433C); // secondary on light
  static const Color textSubDark  = Color(0xFF9A9390); // secondary on dark
  static const Color textMuted    = Color(0xFF8C8C8C); // muted on light
  static const Color textMutedDark= Color(0xFF6B6560); // muted on dark

  // Accents
  static const Color amber        = Color(0xFFD4843A);
  static const Color teal         = Color(0xFF008389);
  static const Color green        = Color(0xFF4CAF7D);
  static const Color red          = Color(0xFFB00020);

  // Borders / fields
  static const Color border       = Color(0xFFDBC1B7); // light border
  static const Color borderDark   = Color(0x14FFFFFF); // dark border
  static const Color fieldBg      = Color(0xFFF4F3F2); // light field bg
  static const Color fieldBgDark  = Color(0x0AFFFFFF); // dark field bg
}

// ─── TEXT STYLES ──────────────────────────────────────────────
class AqarTextStyles {
  AqarTextStyles._();

  // ── Headings ──────────────────────────────────────────────
  static const TextStyle h1 = TextStyle(
    fontSize: 28, fontWeight: FontWeight.w900,
    color: AqarColors.textDark, height: 1.2);

  static const TextStyle h2 = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w800,
    color: AqarColors.textDark, height: 1.3);

  static const TextStyle h3 = TextStyle(
    fontSize: 18, fontWeight: FontWeight.w800,
    color: AqarColors.textDark);

  static const TextStyle h4 = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w700,
    color: AqarColors.textDark);

  // ── Body ──────────────────────────────────────────────────
  static const TextStyle body = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AqarColors.textSub, height: 1.6);

  static const TextStyle bodyBold = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w700,
    color: AqarColors.textDark);

  static const TextStyle small = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400,
    color: AqarColors.textMuted);

  static const TextStyle smallBold = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w700,
    color: AqarColors.textDark);

  // ── Labels ────────────────────────────────────────────────
  static const TextStyle label = TextStyle(
    fontSize: 10, fontWeight: FontWeight.w800,
    letterSpacing: 1.2, color: AqarColors.textMuted);

  static const TextStyle labelPrimary = TextStyle(
    fontSize: 10, fontWeight: FontWeight.w800,
    letterSpacing: 1.2, color: AqarColors.primary);

  // ── Price ─────────────────────────────────────────────────
  static const TextStyle price = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w900,
    color: AqarColors.primary);

  // ── Dark variants ─────────────────────────────────────────
  static const TextStyle h1Dark = TextStyle(
    fontSize: 28, fontWeight: FontWeight.w900,
    color: AqarColors.textLight, height: 1.2);

  static const TextStyle h2Dark = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w800,
    color: AqarColors.textLight);

  static const TextStyle bodyDark = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AqarColors.textSubDark, height: 1.6);

  static const TextStyle smallDark = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400,
    color: AqarColors.textMutedDark);
}

// ─── THEME DATA ───────────────────────────────────────────────
class AqarTheme {
  AqarTheme._();

  /// Light theme — used for post/profile/detail screens
  static ThemeData get light => ThemeData(
    useMaterial3: false,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AqarColors.background,
    primaryColor: AqarColors.primary,

    colorScheme: const ColorScheme.light(
      primary:   AqarColors.primary,
      secondary: AqarColors.amber,
      surface:   AqarColors.surface,
      error:     AqarColors.red,
    ),

    // AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor: AqarColors.surface,
      foregroundColor: AqarColors.textDark,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 17, fontWeight: FontWeight.w800,
        color: AqarColors.textDark),
    ),

    // ElevatedButton
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AqarColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),

    // InputDecoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AqarColors.fieldBg,
      hintStyle: const TextStyle(color: AqarColors.textMuted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AqarColors.border)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AqarColors.border)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AqarColors.primary, width: 1.5)),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AqarColors.red)),
    ),

    // Card
    cardTheme: CardThemeData(
      color: AqarColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AqarColors.border)),
    ),

    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: AqarColors.fieldBg,
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      side: const BorderSide(color: AqarColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: AqarColors.border, thickness: 1),

    // Text
    textTheme: const TextTheme(
      displayLarge:  AqarTextStyles.h1,
      displayMedium: AqarTextStyles.h2,
      headlineMedium:AqarTextStyles.h3,
      titleLarge:    AqarTextStyles.h4,
      bodyLarge:     AqarTextStyles.bodyBold,
      bodyMedium:    AqarTextStyles.body,
      bodySmall:     AqarTextStyles.small,
      labelSmall:    AqarTextStyles.label,
    ),
  );

  /// Dark theme — used for home/auth/chat/admin screens
  static ThemeData get dark => ThemeData(
    useMaterial3: false,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AqarColors.bgDark,
    primaryColor: AqarColors.primary,

    colorScheme: const ColorScheme.dark(
      primary:   AqarColors.primary,
      secondary: AqarColors.amber,
      surface:   AqarColors.surfaceDark,
      error:     AqarColors.red,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AqarColors.surfaceDark,
      foregroundColor: AqarColors.textLight,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 17, fontWeight: FontWeight.w800,
        color: AqarColors.textLight),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AqarColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AqarColors.fieldBgDark,
      hintStyle: const TextStyle(color: AqarColors.textMutedDark, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AqarColors.borderDark)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AqarColors.borderDark)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AqarColors.amber.withOpacity(0.5), width: 1.5)),
    ),

    cardTheme: CardThemeData(
      color: AqarColors.surfaceDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AqarColors.borderDark)),
    ),

    dividerTheme: const DividerThemeData(
      color: AqarColors.borderDark, thickness: 1),

    textTheme: const TextTheme(
      displayLarge:  AqarTextStyles.h1Dark,
      displayMedium: AqarTextStyles.h2Dark,
      headlineMedium:AqarTextStyles.h3,
      titleLarge:    AqarTextStyles.h4,
      bodyLarge:     AqarTextStyles.bodyBold,
      bodyMedium:    AqarTextStyles.bodyDark,
      bodySmall:     AqarTextStyles.smallDark,
      labelSmall:    AqarTextStyles.label,
    ),
  );
}
