import 'package:flutter/material.dart';

abstract class ThemePerso {
  // Couleur principale (Rose Beauté)
  static const Color primaryColor = Color(0xFFE91E63); 
  // Couleur secondaire (Doré/Sable pour le côté luxe)
  static const Color secondaryColor = Color(0xFFF48FB1);

  static final ThemeData modeclair = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      primary: primaryColor,
      secondary: secondaryColor,
    ),
    
    // Style de l'AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),

    // Style des boutons (pour éviter de le refaire à chaque fois)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );

  static final ThemeData modesombre = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF880E4F), // Un rose très foncé
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1A1A1A),
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
  );
}