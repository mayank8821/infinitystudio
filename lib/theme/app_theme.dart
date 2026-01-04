import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors from CSS
  static const Color labsBlack = Color(0xFF050505);
  static const Color labsCard = Color(0xFF131314);
  static const Color labsSurface = Color(0xFF1E1F20);
  static const Color labsBlue = Color(0xFF8AB4F8);
  static const Color labsRed = Color(0xFFF28B82);
  static const Color labsGreen = Color(0xFF81C995);
  static const Color labsYellow = Color(0xFFFDD663);
  static const Color labsBorder = Color(0xFF444746);
  static const Color labsTextPrimary = Color(0xFFE3E3E3);
  static const Color labsTextSecondary = Color(0xFFC4C7C5);

  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleRed = Color(0xFFEA4335);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);

  // Pre-defined TextStyles for high-refresh performance
  static final TextStyle h1 = GoogleFonts.spaceGrotesk(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white);
  static final TextStyle h2 = GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white);
  static final TextStyle bodySmall = GoogleFonts.inter(fontSize: 12, color: labsTextSecondary);
  static final TextStyle bodyMedium = GoogleFonts.inter(fontSize: 14, color: labsTextPrimary);
  static final TextStyle bodyLarge = GoogleFonts.inter(fontSize: 16, color: labsTextPrimary);
  static final TextStyle labelBold = GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold);
  static final TextStyle mono = GoogleFonts.spaceMono();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: labsBlack,
      primaryColor: labsBlue,
      colorScheme: const ColorScheme.dark(
        primary: labsBlue,
        secondary: labsGreen,
        surface: labsCard,
        error: labsRed,
        onSurface: labsTextPrimary,
      ),
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
            fontSize: 57, fontWeight: FontWeight.w400, color: labsTextPrimary),
        displayMedium: GoogleFonts.spaceGrotesk(
            fontSize: 45, fontWeight: FontWeight.w400, color: labsTextPrimary),
        displaySmall: GoogleFonts.spaceGrotesk(
            fontSize: 36, fontWeight: FontWeight.w400, color: labsTextPrimary),
        headlineLarge: GoogleFonts.spaceGrotesk(
            fontSize: 32, fontWeight: FontWeight.w400, color: labsTextPrimary),
        headlineMedium: GoogleFonts.spaceGrotesk(
            fontSize: 28, fontWeight: FontWeight.w400, color: labsTextPrimary),
        headlineSmall: GoogleFonts.spaceGrotesk(
            fontSize: 24, fontWeight: FontWeight.w400, color: labsTextPrimary),
      ),
      cardTheme: const CardThemeData(
        color: labsCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            side: BorderSide(color: Color(0xFF27272a), width: 1)),
      ),
    );
  }
}
