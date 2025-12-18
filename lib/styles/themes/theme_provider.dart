import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  ThemeData _currentThemeData;

  ThemeProvider(this._currentThemeData);

  ThemeData get currentTheme => _currentThemeData;

  void setTheme(ThemeData theme) {
    _currentThemeData = theme;
    notifyListeners();
  }
}
