import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// FORGE design system — dark-first, lime accent, glassmorphism.
///
/// Mirrors the web app's CSS tokens (oklch values approximated as sRGB Hex).
class ForgeTheme {
  ForgeTheme._();

  // Brand colors — match the web app's oklch palette
  static const Color _lime = Color(0xFFBEF264); // primary
  static const Color _limeDark = Color(0xFFA3E635); // primary in dark
  static const Color _cyan = Color(0xFF22D3EE); // chart-2
  static const Color _orange = Color(0xFFFB923C); // chart-3
  static const Color _magenta = Color(0xFFE879F9); // chart-4
  static const Color _violet = Color(0xFFA78BFA); // chart-5

  static const Color _bgDark = Color(0xFF0E0E0F);
  static const Color _bgDarkElev = Color(0xFF171718);
  static const Color _bgLight = Color(0xFFFAFAF7);
  static const Color _bgLightElev = Color(0xFFFFFFFF);

  // Public palette — used by widgets that need direct colors
  static const Color lime = _lime;
  static const Color cyan = _cyan;
  static const Color orange = _orange;
  static const Color magenta = _magenta;
  static const Color violet = _violet;

  static ThemeData get dark => _build(_bgDark, _bgDarkElev, _limeDark, true);
  static ThemeData get light => _build(_bgLight, _bgLightElev, _lime, false);

  static ThemeData _build(Color bg, Color elev, Color primary, bool dark) {
    final fg = dark ? const Color(0xFFF7F7F5) : const Color(0xFF1A1A18);
    final muted = dark ? const Color(0xFF71717A) : const Color(0xFF71717A);
    final border = dark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.08)
        : const Color(0xFF000000).withValues(alpha: 0.08);
    final card = elev;
    final secondary = dark ? const Color(0xFF232325) : const Color(0xFFF0F0EC);

    final base = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: dark ? const Color(0xFF0A0A0A) : const Color(0xFF0A0A0A),
      surface: bg,
      onSurface: fg,
      secondary: secondary,
      onSecondary: fg,
      error: const Color(0xFFEF4444),
      surfaceContainerHighest: elev,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: base,
      scaffoldBackgroundColor: bg,
      brightness: dark ? Brightness.dark : Brightness.light,
      textTheme: GoogleFonts.interTextTheme(
              dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme)
          .copyWith(
        displayLarge: GoogleFonts.inter(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: fg),
        displayMedium: GoogleFonts.inter(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: fg),
        headlineLarge: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: fg),
        headlineMedium: GoogleFonts.inter(
            fontSize: 24, fontWeight: FontWeight.w700, color: fg),
        titleLarge: GoogleFonts.inter(
            fontSize: 20, fontWeight: FontWeight.w700, color: fg),
        titleMedium: GoogleFonts.inter(
            fontSize: 16, fontWeight: FontWeight.w600, color: fg),
        bodyLarge: GoogleFonts.inter(fontSize: 16, color: fg),
        bodyMedium: GoogleFonts.inter(fontSize: 14, color: fg),
        bodySmall: GoogleFonts.inter(fontSize: 12, color: muted),
        labelLarge: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w600, color: fg),
        labelSmall: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: muted),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: secondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: fg, size: 22),
      chipTheme: ChipThemeData(
        backgroundColor: secondary,
        labelStyle:
            GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: border),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
            fontSize: 18, fontWeight: FontWeight.w700, color: fg),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        showDragHandle: true,
        dragHandleColor: muted.withValues(alpha: 0.4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: card,
        contentTextStyle: GoogleFonts.inter(color: fg, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [
        ForgeColors(
          primary: primary,
          cyan: _cyan,
          orange: _orange,
          magenta: _magenta,
          violet: _violet,
          border: border,
          muted: muted,
          card: card,
        ),
      ],
    );
  }
}

/// Design tokens exposed via ThemeExtension so widgets can pull semantic colors.
class ForgeColors extends ThemeExtension<ForgeColors> {
  final Color primary;
  final Color cyan;
  final Color orange;
  final Color magenta;
  final Color violet;
  final Color border;
  final Color muted;
  final Color card;

  const ForgeColors({
    required this.primary,
    required this.cyan,
    required this.orange,
    required this.magenta,
    required this.violet,
    required this.border,
    required this.muted,
    required this.card,
  });

  static ForgeColors of(BuildContext context) =>
      Theme.of(context).extension<ForgeColors>()!;

  @override
  ForgeColors copyWith({
    Color? primary,
    Color? cyan,
    Color? orange,
    Color? magenta,
    Color? violet,
    Color? border,
    Color? muted,
    Color? card,
  }) =>
      ForgeColors(
        primary: primary ?? this.primary,
        cyan: cyan ?? this.cyan,
        orange: orange ?? this.orange,
        magenta: magenta ?? this.magenta,
        violet: violet ?? this.violet,
        border: border ?? this.border,
        muted: muted ?? this.muted,
        card: card ?? this.card,
      );

  @override
  ForgeColors lerp(ForgeColors? other, double t) {
    if (other == null) return this;
    return ForgeColors(
      primary: Color.lerp(primary, other.primary, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
      orange: Color.lerp(orange, other.orange, t)!,
      magenta: Color.lerp(magenta, other.magenta, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      border: Color.lerp(border, other.border, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      card: Color.lerp(card, other.card, t)!,
    );
  }
}
