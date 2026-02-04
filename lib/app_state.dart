import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  // Ton Singleton
  static final AppState _singleton = AppState._internal();
  AppState._internal();
  factory AppState() => _singleton;

  // Variables d'état
  ThemeMode themeChoisi = ThemeMode.light; // Par défaut en clair
  bool estConnect = false;

  // --- LOGIQUE DU THÈME ---
  void changerTheme() {
    if (themeChoisi == ThemeMode.light) {
      themeChoisi = ThemeMode.dark;
    } else {
      themeChoisi = ThemeMode.light;
    }
    notifyListeners();
  }

  // --- TA MÉTHODE UPDATE ---
  // Très utile pour faire des changements rapides
  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }
}