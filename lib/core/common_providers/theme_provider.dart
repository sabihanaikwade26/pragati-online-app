import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  //ThemeMode themeMode = ThemeMode.system;
  ThemeMode themeMode = ThemeMode.light;

  setThemeMode(ThemeMode themeMode) {
    this.themeMode = themeMode;
    notifyListeners();
  }
}
