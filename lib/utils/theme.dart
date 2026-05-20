import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Vibrant Light Palette from Image
  static const Color primaryColor = Color(0xFFFF6B2C); // Vibrant Orange
  static const Color secondaryColor = Color(0xFF00A99D); // Teal/Cyan from image
  static const Color accentColor = Color(0xFFFF9F66); // Lighter Orange
  static const Color backgroundColor = Color(0xFFF1F5F9); // Very Light Grey/Blue background
  static const Color scaffoldBackground = Color(0xFF25A18E); // Teal Background
  static const Color surfaceColor = Colors.white; // Pure white for cards
  static const Color errorColor = Color(0xFFFF4D4D);
  static const Color onPrimary = Colors.white;
  static const Color onSurface = Color(0xFF1E293B); // Dark text for light background
  static const Color onSurfaceSubtle = Color(0xFF64748B); // Muted text

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: scaffoldBackground,
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        error: errorColor,
        onPrimary: onPrimary,
        onSurface: onSurface,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
        headlineLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: onSurface, fontSize: 32),
        headlineSmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: onSurface),
        titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: onSurface, fontSize: 22),
        titleMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: onSurface),
        bodyLarge: GoogleFonts.plusJakartaSans(color: onSurface),
        bodyMedium: GoogleFonts.plusJakartaSans(color: onSurfaceSubtle),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        hintStyle: const TextStyle(color: onSurfaceSubtle),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.grey.withOpacity(0.1)),
        ),
        color: surfaceColor,
      ),
    );
  }

  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 15,
        offset: const Offset(0, 5),
      ),
    ],
    border: Border.all(color: Colors.grey.withOpacity(0.1)),
  );

  static LinearGradient primaryGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryColor, accentColor],
  );

  static LinearGradient errorGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [errorColor, Color(0xFFFF7676)],
  );
}
