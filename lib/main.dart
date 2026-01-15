import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/quotes_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/collections_provider.dart';
import 'services/supabase_service.dart';
import 'services/shared_preferences_service.dart';
import 'services/notification_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await SharedPreferencesService.initialize();
  await NotificationService.initialize();
  
  // Initialize Supabase (user needs to add their credentials)
  // Uncomment and add your Supabase credentials in app_constants.dart
  try {
    if (AppConstants.supabaseUrl != 'YOUR_SUPABASE_URL' &&
        AppConstants.supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY') {
      await SupabaseService.initialize();
    }
  } catch (e) {
    debugPrint('Supabase initialization failed: $e');
    debugPrint('Please configure Supabase credentials in app_constants.dart');
  }
  
  runApp(const QuoteVaultApp());
}

class QuoteVaultApp extends StatelessWidget {
  const QuoteVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => QuotesProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => CollectionsProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: themeProvider.getLightTheme().copyWith(
              textTheme: GoogleFonts.interTextTheme(
                themeProvider.getLightTheme().textTheme,
              ),
            ),
            darkTheme: themeProvider.getDarkTheme().copyWith(
              textTheme: GoogleFonts.interTextTheme(
                themeProvider.getDarkTheme().textTheme,
              ),
            ),
            themeMode: themeProvider.themeMode,
            home: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                if (authProvider.isAuthenticated) {
                  return const HomeScreen();
                }
                return const LoginScreen();
              },
            ),
          );
        },
      ),
    );
  }
}
