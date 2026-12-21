import 'package:customerapp/utils/custom_page_transition_builder.dart';
import 'package:flutter/material.dart';

class AppTheme {
  // Color Palett

  static const Color primary = Color(0xFFB4E17A);
  static const Color primaryDisable = Color(0x80B4E17A);
  static const Color primaryDark = Color(0xFF648737);
  static const Color primaryDarkText = Color(0xFF78AB35);
  static const Color black = Color(0xFF1B1B1B);
  static const Color white = Color(0xFFFFFFFF);

  // Supporting colors
  static const Color lightCyan = Color(0xFFE4F6FA);
  static const Color lighterCyan = Color(0xFFF1FDFF);
  static const Color offWhite = Color(0xFFF1F4F8);
  static const Color background = Color(0xFFFFFFFF);
  static const Color bgGrey = Color(0xFFF8F8F6);
  static const Color greyText = Color(0xFF989898);
  static const Color greyDark = Color(0xFF6C665B);
  static const Color greyStart = Color(0xFF868787);
  static const Color greyEnd = Color(0xFF1F2020);
  static const Color red = Colors.red;
  static const Color redText = Color(0xFFB85450);
  static const Color fillColor = Color(0xFFF1F4F8);
  static const Color orangeAccent = Color(0xFFD2711B);
  static const Color orangeLight = Color(0xFFFFEBD9);
  static const Color greenLight = Color(0xFFE8F5E9);
  static const Color greenAccent = Color(0xFF4CAF50);
  static const Color pendingGrey = Color(0xFF9E9E9E);
  static const Color pendingBg = Color(0xFFF5F5F5);

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Inter',
      primaryColor: primary,
      scaffoldBackgroundColor: background,

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CustomPageTransitionBuilder(),
          TargetPlatform.iOS: CustomPageTransitionBuilder(),
        },
      ),

      colorScheme: const ColorScheme.light(
        // primary: primary,
        primary: primary,
        onPrimary: black,
        secondary: primary,
        onSecondary: black,
        surface: white,
        onSurface: black,
        surfaceVariant: lightCyan,
        error: red,
        onError: black,
        outline: greyStart,
        shadow: greyEnd,
      ),

      // AppBar
      appBarTheme: const AppBarTheme(
        foregroundColor: black,
        elevation: 0,
        leadingWidth: 80,
        actionsPadding: EdgeInsets.only(right: 14),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        // centerTitle: true,
        titleTextStyle: TextStyle(
          color: black,
          fontSize: 22,
          fontFamily: "Monserrat",
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),

      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: black,
          side: const BorderSide(color: primary, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),

      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFF1F4F8),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: red, width: 1),
        ),
        errorStyle: TextStyle(color: AppTheme.red),
        floatingLabelStyle: TextStyle(color: AppTheme.primary),
        labelStyle: const TextStyle(color: greyStart),
        hintStyle: TextStyle(
          color: greyStart.withOpacity(0.8),
          fontWeight: FontWeight.w400,
        ),
      ),

      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: black,
          fontSize: 32,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          color: black,
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        displaySmall: TextStyle(
          color: black,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
        headlineLarge: TextStyle(
          color: black,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: TextStyle(
          color: black,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(
          color: black,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: black,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: black,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          color: greyStart,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
        bodyLarge: TextStyle(
          color: black,
          fontSize: 16,
          fontWeight: FontWeight.normal,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          color: black,
          fontSize: 14,
          fontWeight: FontWeight.normal,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          color: greyStart,
          fontSize: 12,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          color: black,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        labelMedium: TextStyle(
          color: greyStart,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        labelSmall: TextStyle(
          color: greyStart,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: primary,
        unselectedItemColor: greyStart,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: white,
        elevation: 4,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: greyStart.withOpacity(0.2),
        thickness: 1,
        space: 1,
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: lightCyan,
        selectedColor: primary,
        labelStyle: const TextStyle(
          color: black,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: black,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: black,
        contentTextStyle: const TextStyle(
          color: white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return greyStart;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return lightCyan;
          }
          return offWhite;
        }),
      ),

      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(white),
        side: const BorderSide(color: greyStart, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),

      // Progress Indicator
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primary,
        circularTrackColor: lightCyan,
        linearTrackColor: lightCyan,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: Colors.white,
        hourMinuteShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        hourMinuteTextColor: Colors.black,
        hourMinuteColor: AppTheme.primary.withOpacity(0.10),

        hourMinuteTextStyle: const TextStyle(
          fontSize: 26, // ↓ smaller than 32
          fontWeight: FontWeight.w600,
        ),

        dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? Colors.black
              : Colors.black;
        }),

        dayPeriodColor: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppTheme.primary.withOpacity(0.3)
              : Colors.grey.shade100;
        }),
      ),
    );
  }

  static LinearGradient get greyGradient => const LinearGradient(
    colors: [greyStart, greyEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
