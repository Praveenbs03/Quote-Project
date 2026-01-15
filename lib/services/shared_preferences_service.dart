import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class SharedPreferencesService {
  static SharedPreferences? _prefs;

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('SharedPreferences not initialized. Call initialize() first.');
    }
    return _prefs!;
  }

  // Theme
  static Future<void> setThemeMode(String mode) async {
    await prefs.setString(AppConstants.keyThemeMode, mode);
  }

  static String? getThemeMode() {
    return prefs.getString(AppConstants.keyThemeMode);
  }

  // Accent Color
  static Future<void> setAccentColor(String color) async {
    await prefs.setString(AppConstants.keyAccentColor, color);
  }

  static String? getAccentColor() {
    return prefs.getString(AppConstants.keyAccentColor) ?? AppConstants.accentColorIndigo;
  }

  // Font Size
  static Future<void> setFontSize(double size) async {
    await prefs.setDouble(AppConstants.keyFontSize, size);
  }

  static double getFontSize() {
    return prefs.getDouble(AppConstants.keyFontSize) ?? AppConstants.defaultFontSize;
  }

  // Daily Notification
  static Future<void> setDailyNotificationEnabled(bool enabled) async {
    await prefs.setBool(AppConstants.keyDailyNotificationEnabled, enabled);
  }

  static bool getDailyNotificationEnabled() {
    return prefs.getBool(AppConstants.keyDailyNotificationEnabled) ?? false;
  }

  // Notification Time
  static Future<void> setNotificationTime(String time) async {
    await prefs.setString(AppConstants.keyNotificationTime, time);
  }

  static String getNotificationTime() {
    return prefs.getString(AppConstants.keyNotificationTime) ?? AppConstants.defaultNotificationTime;
  }

  // Quote of the Day
  static Future<void> setQuoteOfTheDay(String quoteId, String date) async {
    await prefs.setString(AppConstants.keyQuoteOfTheDay, quoteId);
    await prefs.setString(AppConstants.keyQuoteOfTheDayDate, date);
  }

  static String? getQuoteOfTheDayId() {
    return prefs.getString(AppConstants.keyQuoteOfTheDay);
  }

  static String? getQuoteOfTheDayDate() {
    return prefs.getString(AppConstants.keyQuoteOfTheDayDate);
  }

  static bool isQuoteOfTheDayCurrent() {
    final savedDate = getQuoteOfTheDayDate();
    if (savedDate == null) return false;
    
    final today = DateTime.now().toIso8601String().split('T')[0];
    return savedDate == today;
  }
}
