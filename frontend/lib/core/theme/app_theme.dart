import 'package:flutter/material.dart';

/// Semantic design tokens shared across both executive Dark and Light modes.
@immutable
class EmployeeHighlightTheme extends ThemeExtension<EmployeeHighlightTheme> {
  const EmployeeHighlightTheme({
    required this.highlightSurface,
    required this.highlightBorder,
    required this.highlightBadgeBg,
    required this.highlightBadgeFg,
    required this.highlightAccent,
    required this.highlightLegendBody,
    required this.neutralCardSurface,
    required this.neutralCardBorder,
    required this.inactiveSurface,
    required this.inactiveBorder,
    required this.inactiveText,
    required this.sidebarSurface,
    required this.sidebarSelectedBg,
    required this.elevatedSurface,
    required this.inputFill,
    required this.pillBg,
    required this.pillText,
    required this.activeStatusBg,
    required this.activeStatusFg,
    required this.crimsonAccent,
    required this.crimsonSoftBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  final Color highlightSurface;
  final Color highlightBorder;
  final Color highlightBadgeBg;
  final Color highlightBadgeFg;
  final Color highlightAccent;
  final Color highlightLegendBody;
  final Color neutralCardSurface;
  final Color neutralCardBorder;
  final Color inactiveSurface;
  final Color inactiveBorder;
  final Color inactiveText;
  final Color sidebarSurface;
  final Color sidebarSelectedBg;
  final Color elevatedSurface;
  final Color inputFill;
  final Color pillBg;
  final Color pillText;
  final Color activeStatusBg;
  final Color activeStatusFg;
  final Color crimsonAccent;
  final Color crimsonSoftBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  static const executive = EmployeeHighlightTheme(
    highlightSurface: Color(0xFF111A16),
    highlightBorder: Color(0x8C10B981),
    highlightBadgeBg: Color(0xFF064E3B),
    highlightBadgeFg: Color(0xFF34D399),
    highlightAccent: Color(0xFF10B981),
    highlightLegendBody: Color(0xFFD1FAE5),
    neutralCardSurface: Color(0xFF14171D),
    neutralCardBorder: Color(0xFF232833),
    inactiveSurface: Color(0xFF0F1116),
    inactiveBorder: Color(0xFF1B1F28),
    inactiveText: Color(0xFF7C8596),
    sidebarSurface: Color(0xFF0E1015),
    sidebarSelectedBg: Color(0xFF171B23),
    elevatedSurface: Color(0xFF181C24),
    inputFill: Color(0xFF101319),
    pillBg: Color(0xFF1B1F28),
    pillText: Color(0xFFD1D5DB),
    activeStatusBg: Color(0x24DC2626),
    activeStatusFg: Color(0xFFFCA5A5),
    crimsonAccent: Color(0xFFDC2626),
    crimsonSoftBg: Color(0x24DC2626),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF6B7280),
  );

  static const executiveLight = EmployeeHighlightTheme(
    highlightSurface: Color(0xFFECFDF5),
    highlightBorder: Color(0xFF10B981),
    highlightBadgeBg: Color(0xFFD1FAE5),
    highlightBadgeFg: Color(0xFF065F46),
    highlightAccent: Color(0xFF059669),
    highlightLegendBody: Color(0xFF065F46),
    neutralCardSurface: Color(0xFFFFFFFF),
    neutralCardBorder: Color(0xFFE2E8F0),
    inactiveSurface: Color(0xFFF8FAFC),
    inactiveBorder: Color(0xFFE2E8F0),
    inactiveText: Color(0xFF64748B),
    sidebarSurface: Color(0xFFFFFFFF),
    sidebarSelectedBg: Color(0xFFF1F5F9),
    elevatedSurface: Color(0xFFFFFFFF),
    inputFill: Color(0xFFFFFFFF),
    pillBg: Color(0xFFF1F5F9),
    pillText: Color(0xFF334155),
    activeStatusBg: Color(0xFFFEE2E2),
    activeStatusFg: Color(0xFFB91C1C),
    crimsonAccent: Color(0xFFDC2626),
    crimsonSoftBg: Color(0x1ADC2626),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
  );

  @override
  EmployeeHighlightTheme copyWith({
    Color? highlightSurface,
    Color? highlightBorder,
    Color? highlightBadgeBg,
    Color? highlightBadgeFg,
    Color? highlightAccent,
    Color? highlightLegendBody,
    Color? neutralCardSurface,
    Color? neutralCardBorder,
    Color? inactiveSurface,
    Color? inactiveBorder,
    Color? inactiveText,
    Color? sidebarSurface,
    Color? sidebarSelectedBg,
    Color? elevatedSurface,
    Color? inputFill,
    Color? pillBg,
    Color? pillText,
    Color? activeStatusBg,
    Color? activeStatusFg,
    Color? crimsonAccent,
    Color? crimsonSoftBg,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
  }) {
    return EmployeeHighlightTheme(
      highlightSurface: highlightSurface ?? this.highlightSurface,
      highlightBorder: highlightBorder ?? this.highlightBorder,
      highlightBadgeBg: highlightBadgeBg ?? this.highlightBadgeBg,
      highlightBadgeFg: highlightBadgeFg ?? this.highlightBadgeFg,
      highlightAccent: highlightAccent ?? this.highlightAccent,
      highlightLegendBody: highlightLegendBody ?? this.highlightLegendBody,
      neutralCardSurface: neutralCardSurface ?? this.neutralCardSurface,
      neutralCardBorder: neutralCardBorder ?? this.neutralCardBorder,
      inactiveSurface: inactiveSurface ?? this.inactiveSurface,
      inactiveBorder: inactiveBorder ?? this.inactiveBorder,
      inactiveText: inactiveText ?? this.inactiveText,
      sidebarSurface: sidebarSurface ?? this.sidebarSurface,
      sidebarSelectedBg: sidebarSelectedBg ?? this.sidebarSelectedBg,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      inputFill: inputFill ?? this.inputFill,
      pillBg: pillBg ?? this.pillBg,
      pillText: pillText ?? this.pillText,
      activeStatusBg: activeStatusBg ?? this.activeStatusBg,
      activeStatusFg: activeStatusFg ?? this.activeStatusFg,
      crimsonAccent: crimsonAccent ?? this.crimsonAccent,
      crimsonSoftBg: crimsonSoftBg ?? this.crimsonSoftBg,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  EmployeeHighlightTheme lerp(
    covariant ThemeExtension<EmployeeHighlightTheme>? other,
    double t,
  ) {
    if (other is! EmployeeHighlightTheme) {
      return this;
    }
    return EmployeeHighlightTheme(
      highlightSurface: Color.lerp(
        highlightSurface,
        other.highlightSurface,
        t,
      )!,
      highlightBorder: Color.lerp(highlightBorder, other.highlightBorder, t)!,
      highlightBadgeBg: Color.lerp(
        highlightBadgeBg,
        other.highlightBadgeBg,
        t,
      )!,
      highlightBadgeFg: Color.lerp(
        highlightBadgeFg,
        other.highlightBadgeFg,
        t,
      )!,
      highlightAccent: Color.lerp(highlightAccent, other.highlightAccent, t)!,
      highlightLegendBody: Color.lerp(
        highlightLegendBody,
        other.highlightLegendBody,
        t,
      )!,
      neutralCardSurface: Color.lerp(
        neutralCardSurface,
        other.neutralCardSurface,
        t,
      )!,
      neutralCardBorder: Color.lerp(
        neutralCardBorder,
        other.neutralCardBorder,
        t,
      )!,
      inactiveSurface: Color.lerp(inactiveSurface, other.inactiveSurface, t)!,
      inactiveBorder: Color.lerp(inactiveBorder, other.inactiveBorder, t)!,
      inactiveText: Color.lerp(inactiveText, other.inactiveText, t)!,
      sidebarSurface: Color.lerp(sidebarSurface, other.sidebarSurface, t)!,
      sidebarSelectedBg: Color.lerp(
        sidebarSelectedBg,
        other.sidebarSelectedBg,
        t,
      )!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      pillBg: Color.lerp(pillBg, other.pillBg, t)!,
      pillText: Color.lerp(pillText, other.pillText, t)!,
      activeStatusBg: Color.lerp(activeStatusBg, other.activeStatusBg, t)!,
      activeStatusFg: Color.lerp(activeStatusFg, other.activeStatusFg, t)!,
      crimsonAccent: Color.lerp(crimsonAccent, other.crimsonAccent, t)!,
      crimsonSoftBg: Color.lerp(crimsonSoftBg, other.crimsonSoftBg, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData get executiveDark => _buildTheme(
    brightness: Brightness.dark,
    scaffoldBg: const Color(0xFF090B0E),
    dialogBg: const Color(0xFF12151C),
    tokens: EmployeeHighlightTheme.executive,
  );

  static ThemeData get executiveLight => _buildTheme(
    brightness: Brightness.light,
    scaffoldBg: const Color(0xFFF3F5F8),
    dialogBg: Colors.white,
    tokens: EmployeeHighlightTheme.executiveLight,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color scaffoldBg,
    required Color dialogBg,
    required EmployeeHighlightTheme tokens,
  }) {
    const crimson = Color(0xFFDC2626);
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: crimson,
      brightness: brightness,
      primary: crimson,
      onPrimary: Colors.white,
      surface: tokens.neutralCardSurface,
      onSurface: tokens.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.sidebarSurface,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dialogBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.neutralCardBorder),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.neutralCardBorder,
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: crimson,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.neutralCardSurface,
        selectedColor: tokens.crimsonSoftBg,
        checkmarkColor: isDark ? const Color(0xFFF87171) : crimson,
        side: BorderSide(color: tokens.neutralCardBorder),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          color: tokens.textSecondary,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.elevatedSurface,
        contentTextStyle: TextStyle(color: tokens.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.neutralCardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.inputFill,
        labelStyle: TextStyle(color: tokens.textSecondary, fontSize: 13),
        hintStyle: TextStyle(color: tokens.textMuted, fontSize: 13.5),
        prefixIconColor: tokens.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.neutralCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.neutralCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: crimson, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF87171)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF87171), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      extensions: [tokens],
    );
  }
}
