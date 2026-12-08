import 'package:material_ui/material_ui.dart';
import '../../models/loan_status.dart';

/// Design tokens and Material 3 light & dark themes matching the Stitch
/// ShelfMate design system.
class AppTheme {
  // Core brand & surface palette
  static const Color primaryColor = Color(0xFF006D77);
  static const Color primaryContainerLight = Color(0xFFE0F2F3);
  static const Color primaryContainerDark = Color(0xFF10383D);
  static const Color secondaryColor = Color(0xFF83C5BE);
  static const Color accentColor = Color(0xFFE29578);

  // Light surfaces & text
  static const Color surfaceColor = Color(0xFFFAF9F6);
  static const Color cardColorLight = Color(0xFFFFFFFF);
  static const Color cardBorderLight = Color(0xFFE1E3DE);
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF5D605C);

  // Dark surfaces & text
  static const Color primaryDarkColor = Color(0xFF4FD1DC);
  static const Color surfaceDarkColor = Color(0xFF111414);
  static const Color cardColorDark = Color(0xFF1A1F1F);
  static const Color cardBorderDark = Color(0xFF2B3232);
  static const Color textPrimaryDark = Color(0xFFF1F5F4);
  static const Color textSecondaryDark = Color(0xFF9EA8A7);

  // Semantic status tokens (Light)
  static const Color overdueFgLight = Color(0xFFDC2626);
  static const Color overdueBgLight = Color(0xFFFEE2E2);
  static const Color dueSoonFgLight = Color(0xFFD97706);
  static const Color dueSoonBgLight = Color(0xFFFEF3C7);
  static const Color returnedFgLight = Color(0xFF15803D);
  static const Color returnedBgLight = Color(0xFFDCFCE7);
  static const Color onScheduleFgLight = Color(0xFF006D77);
  static const Color onScheduleBgLight = Color(0xFFE0F2F3);

  // Semantic status tokens (Dark)
  static const Color overdueFgDark = Color(0xFFFCA5A5);
  static const Color overdueBgDark = Color(0xFF3F1A1A);
  static const Color dueSoonFgDark = Color(0xFFFCD34D);
  static const Color dueSoonBgDark = Color(0xFF3B2B12);
  static const Color returnedFgDark = Color(0xFF86EFAC);
  static const Color returnedBgDark = Color(0xFF143322);
  static const Color onScheduleFgDark = Color(0xFF67E8F9);
  static const Color onScheduleBgDark = Color(0xFF10383D);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color cardBackground(BuildContext context) =>
      isDark(context) ? cardColorDark : cardColorLight;

  static Color cardBorder(BuildContext context) =>
      isDark(context) ? cardBorderDark : cardBorderLight;

  static Color subtleFill(BuildContext context) =>
      isDark(context) ? const Color(0xFF222828) : const Color(0xFFF4F4F0);

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? textPrimaryDark : textPrimaryLight;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? textSecondaryDark : textSecondaryLight;

  static Color brandTeal(BuildContext context) =>
      isDark(context) ? primaryDarkColor : primaryColor;

  static Color brandTealContainer(BuildContext context) =>
      isDark(context) ? primaryContainerDark : primaryContainerLight;

  static ({Color fg, Color bg}) urgencyColors(
    BuildContext context,
    DueUrgency urgency,
  ) {
    final dark = isDark(context);
    switch (urgency) {
      case DueUrgency.overdue:
        return (
          fg: dark ? overdueFgDark : overdueFgLight,
          bg: dark ? overdueBgDark : overdueBgLight,
        );
      case DueUrgency.dueToday:
      case DueUrgency.dueTomorrow:
      case DueUrgency.dueSoon:
        return (
          fg: dark ? dueSoonFgDark : dueSoonFgLight,
          bg: dark ? dueSoonBgDark : dueSoonBgLight,
        );
      case DueUrgency.returned:
        return (
          fg: dark ? returnedFgDark : returnedFgLight,
          bg: dark ? returnedBgDark : returnedBgLight,
        );
      case DueUrgency.onSchedule:
        return (
          fg: dark ? onScheduleFgDark : onScheduleFgLight,
          bg: dark ? onScheduleBgDark : onScheduleBgLight,
        );
    }
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: primaryContainerLight,
      onPrimaryContainer: const Color(0xFF004D54),
      secondary: secondaryColor,
      tertiary: accentColor,
      surface: surfaceColor,
      onSurface: textPrimaryLight,
      error: overdueFgLight,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: surfaceColor,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: surfaceColor,
      foregroundColor: textPrimaryLight,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: textPrimaryLight,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cardColorLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: cardBorderLight, width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFEEEEEA),
      thickness: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 2,
      backgroundColor: cardColorLight,
      surfaceTintColor: Colors.transparent,
      indicatorColor: primaryContainerLight,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          );
        }
        return const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textSecondaryLight,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: primaryColor);
        }
        return const IconThemeData(color: textSecondaryLight);
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColorLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: textSecondaryLight, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: cardBorderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: cardBorderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryDarkColor,
      onPrimary: const Color(0xFF00373D),
      primaryContainer: primaryContainerDark,
      onPrimaryContainer: const Color(0xFF9FF0FB),
      secondary: secondaryColor,
      tertiary: accentColor,
      surface: surfaceDarkColor,
      onSurface: textPrimaryDark,
      error: overdueFgDark,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: surfaceDarkColor,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: surfaceDarkColor,
      foregroundColor: textPrimaryDark,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: textPrimaryDark,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cardColorDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: cardBorderDark, width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    dividerTheme: const DividerThemeData(
      color: cardBorderDark,
      thickness: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 2,
      backgroundColor: cardColorDark,
      surfaceTintColor: Colors.transparent,
      indicatorColor: primaryContainerDark,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: primaryDarkColor,
          );
        }
        return const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textSecondaryDark,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: primaryDarkColor);
        }
        return const IconThemeData(color: textSecondaryDark);
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColorDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: textSecondaryDark, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: cardBorderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: cardBorderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primaryDarkColor, width: 1.5),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryDarkColor,
      foregroundColor: const Color(0xFF00373D),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryDarkColor,
        foregroundColor: const Color(0xFF00373D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
