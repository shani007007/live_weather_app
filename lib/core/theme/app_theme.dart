import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:live_weather_app/models/weather_model.dart';

class AppTheme {
  // Base glass color with opacity
  static final Color _glassColor = Colors.white.withOpacity(0.2);
  static final Color _glassDarkColor = Colors.black.withOpacity(0.2);

  // Text colors for day/night backgrounds
  static final Color _dayTextColor = Colors.black87;
  static final Color _nightTextColor = Colors.white70;

  // Light Theme
  static ThemeData lightTheme = ThemeData(
    fontFamily: GoogleFonts.poppins().fontFamily,
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.transparent, // will use background image
    primaryColor: Colors.blueGrey[600],
    colorScheme: ColorScheme.light(
      primary: Colors.blueGrey[700]!,
      secondary: Colors.cyan[600]!,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(
      TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: _dayTextColor,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: _dayTextColor,
        ),
        bodyMedium: TextStyle(fontSize: 16, color: _dayTextColor),
      ),
    ),
    cardColor: _glassColor,
    cardTheme: CardThemeData(
      color: _glassColor,
      elevation: 10,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: _glassColor,
      elevation: 0,
      iconTheme: IconThemeData(color: _dayTextColor),
      titleTextStyle: TextStyle(
        color: _dayTextColor,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _glassColor,
      selectedItemColor: Colors.blueGrey[800],
      unselectedItemColor: Colors.black54,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Colors.blueGrey.withOpacity(0.8),
      foregroundColor: Colors.white,
    ),
  );

  // Dark Theme (for night or snow)
  static ThemeData darkTheme = ThemeData(
    fontFamily: GoogleFonts.poppins().fontFamily,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.transparent, // will use background image
    primaryColor: Colors.blueGrey[300],
    colorScheme: ColorScheme.dark(
      primary: Colors.blueGrey[200]!,
      secondary: Colors.cyan[300]!,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(
      TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: _nightTextColor,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: _nightTextColor,
        ),
        bodyMedium: TextStyle(fontSize: 16, color: _nightTextColor),
      ),
    ),
    cardColor: _glassDarkColor,
    cardTheme: CardThemeData(
      color: _glassDarkColor,
      elevation: 10,
      shadowColor: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: _glassDarkColor,
      elevation: 0,
      iconTheme: IconThemeData(color: _nightTextColor),
      titleTextStyle: TextStyle(
        color: _nightTextColor,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _glassDarkColor,
      selectedItemColor: Colors.cyan[300],
      unselectedItemColor: Colors.white70,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Colors.cyan.withOpacity(0.8),
      foregroundColor: Colors.black87,
    ),
  );

  /// Utility: Returns text color depending on day/night or snow
  static Color getTextColor(WeatherModel? weather) {
    if (weather == null) return _dayTextColor;

    if (!weather.isDayTime) return _nightTextColor;

    final condition = weather.weatherCondition.toLowerCase();
    if (condition.contains('snow')) return Colors.black87;

    return _dayTextColor;
  }

  /// Utility: Returns glass color depending on day/night or snow
  static Color getGlassColor(WeatherModel? weather) {
    if (weather == null) return _glassColor;

    if (!weather.isDayTime) return _glassDarkColor;

    final condition = weather.weatherCondition.toLowerCase();
    if (condition.contains('snow')) return Colors.white.withOpacity(0.25);

    return _glassColor;
  }
}
