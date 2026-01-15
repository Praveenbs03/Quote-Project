class AppConstants {
  // App Info
  static const String appName = 'QuoteVault';
  static const String appTagline = 'Words that unlock the soul';
  static const String appSubtagline = 'Capture wisdom, one vault at a time.';
  static const String appVersion = '3.2.1';
  static const int appBuild = 420;
  
  // Supabase Configuration
  // TODO: Replace with your Supabase project URL and anon key
  static const String supabaseUrl = 'https://jdvnbziasstrwlkukfui.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Impkdm5iemlhc3N0cndsa3VrZnVpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgzOTQ4MDIsImV4cCI6MjA4Mzk3MDgwMn0.vDU8DNh8AYz-nNUIbzMs4mqbMJeUDGRmnMyfC6026Nw';
  
  // Quote Categories
  static const List<String> categories = [
    'Motivation',
    'Love',
    'Success',
    'Wisdom',
    'Humor',
  ];
  
  // Storage Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyAccentColor = 'accent_color';
  static const String keyFontSize = 'font_size';
  static const String keyDailyNotificationEnabled = 'daily_notification_enabled';
  static const String keyNotificationTime = 'notification_time';
  static const String keyQuoteOfTheDay = 'quote_of_the_day';
  static const String keyQuoteOfTheDayDate = 'quote_of_the_day_date';
  
  // Notification IDs
  static const int dailyQuoteNotificationId = 1;
  
  // Pagination
  static const int quotesPerPage = 20;
  
  // Default Values
  static const double defaultFontSize = 18.0;
  static const double minFontSize = 14.0;
  static const double maxFontSize = 28.0;
  static const String defaultNotificationTime = '08:00';
  
  // Accent Colors
  static const String accentColorIndigo = 'indigo';
  static const String accentColorTeal = 'teal';
  static const String accentColorPurple = 'purple';
  
  static const List<String> accentColors = [
    accentColorIndigo,
    accentColorTeal,
    accentColorPurple,
  ];
}
