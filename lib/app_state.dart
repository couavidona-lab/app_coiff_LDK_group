import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  
  static final AppState _singleton = AppState._internal();
  AppState._internal();
  factory AppState() => _singleton;

  
  ThemeMode themeChoisi = ThemeMode.light; // Par défaut en clair
  bool estConnect = false;

  
  void changerTheme() {
    if (themeChoisi == ThemeMode.light) {
      themeChoisi = ThemeMode.dark;
    } else {
      themeChoisi = ThemeMode.light;
    }
    notifyListeners();
  }


  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }
}