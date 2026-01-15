import 'package:flutter/material.dart';
import '../services/shared_preferences_service.dart';
import '../constants/app_constants.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  String _accentColor = AppConstants.accentColorIndigo;
  double _fontSize = AppConstants.defaultFontSize;

  ThemeMode get themeMode => _themeMode;
  String get accentColor => _accentColor;
  double get fontSize => _fontSize;

  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  Color get accentColorValue {
    switch (_accentColor) {
      case AppConstants.accentColorIndigo:
        return Colors.indigo;
      case AppConstants.accentColorTeal:
        return Colors.teal;
      case AppConstants.accentColorPurple:
        return Colors.purple;
      default:
        return Colors.indigo;
    }
  }

  ThemeProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    await SharedPreferencesService.initialize();
    
    final savedTheme = SharedPreferencesService.getThemeMode();
    if (savedTheme != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == 'ThemeMode.$savedTheme',
        orElse: () => ThemeMode.system,
      );
    }
    
    final savedAccentColor = SharedPreferencesService.getAccentColor();
    if (savedAccentColor != null) {
      _accentColor = savedAccentColor;
    }
    _fontSize = SharedPreferencesService.getFontSize();
    
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await SharedPreferencesService.setThemeMode(mode.toString().split('.').last);
    notifyListeners();
  }

  Future<void> setAccentColor(String color) async {
    _accentColor = color;
    await SharedPreferencesService.setAccentColor(color);
    notifyListeners();
  }

  Future<void> setFontSize(double size) async {
    _fontSize = size.clamp(AppConstants.minFontSize, AppConstants.maxFontSize);
    await SharedPreferencesService.setFontSize(_fontSize);
    notifyListeners();
  }

  ThemeData getLightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColorValue,
        brightness: Brightness.light,
      ),
      fontFamily: 'Inter',
    );
  }

  ThemeData getDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColorValue,
        brightness: Brightness.dark,
      ),
      fontFamily: 'Inter',
    );
  }
}
