import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/quotes_provider.dart';
import '../../services/notification_service.dart';
import '../../services/shared_preferences_service.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    NotificationService.initialize();
  }

  Future<void> _selectNotificationTime(BuildContext context) async {
    final currentTime = SharedPreferencesService.getNotificationTime();
    final timeParts = currentTime.split(':');
    final initialHour = int.parse(timeParts[0]);
    final initialMinute = int.parse(timeParts[1]);

    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: initialHour,
        minute: initialMinute,
      ),
    );

    if (result != null) {
      final timeString =
          '${result.hour.toString().padLeft(2, '0')}:${result.minute.toString().padLeft(2, '0')}';
      await SharedPreferencesService.setNotificationTime(timeString);

      final isEnabled = SharedPreferencesService.getDailyNotificationEnabled();
      if (isEnabled) {
        final quotesProvider =
            Provider.of<QuotesProvider>(context, listen: false);
        if (quotesProvider.quoteOfTheDay != null) {
          await NotificationService.scheduleDailyQuoteNotification(
            quotesProvider.quoteOfTheDay!,
            timeString,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final accentColor = themeProvider.accentColorValue;
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Appearance Section
          Text(
            AppStrings.appearance,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text(AppStrings.darkMode),
                  subtitle: const Text('Toggle dark mode'),
                  secondary: Icon(Icons.dark_mode, color: accentColor),
                  value: themeProvider.themeMode == ThemeMode.dark ||
                      (themeProvider.themeMode == ThemeMode.system &&
                          isDark),
                  onChanged: (value) {
                    themeProvider.setThemeMode(
                      value ? ThemeMode.dark : ThemeMode.light,
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text(AppStrings.accentColor),
                  subtitle: const Text('Choose your accent color'),
                  leading: Icon(Icons.palette, color: accentColor),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: AppConstants.accentColors.map((color) {
                      final isSelected = themeProvider.accentColor == color;
                      Color colorValue;
                      switch (color) {
                        case AppConstants.accentColorIndigo:
                          colorValue = Colors.indigo;
                          break;
                        case AppConstants.accentColorTeal:
                          colorValue = Colors.teal;
                          break;
                        case AppConstants.accentColorPurple:
                          colorValue = Colors.purple;
                          break;
                        default:
                          colorValue = Colors.indigo;
                      }
                      return GestureDetector(
                        onTap: () => themeProvider.setAccentColor(color),
                        child: Container(
                          width: 32,
                          height: 32,
                          margin: const EdgeInsets.only(left: 8),
                          decoration: BoxDecoration(
                            color: colorValue,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? accentColor
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Typography Section
          Text(
            AppStrings.typography,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Design is not just what it looks like and feels like. Design is how it works.',
                        style: TextStyle(
                          fontSize: themeProvider.fontSize,
                          fontStyle: FontStyle.italic,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '— STEVE JOBS',
                        style: TextStyle(
                          fontSize: themeProvider.fontSize * 0.8,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  title: const Text(AppStrings.adjustFontSize),
                  leading: const Text('A', style: TextStyle(fontSize: 14)),
                  trailing: const Text('A', style: TextStyle(fontSize: 28)),
                  subtitle: Slider(
                    value: themeProvider.fontSize,
                    min: AppConstants.minFontSize,
                    max: AppConstants.maxFontSize,
                    divisions: 14,
                    label: '${themeProvider.fontSize.toInt()}',
                    onChanged: (value) {
                      themeProvider.setFontSize(value);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Daily Inspiration Section
          Text(
            AppStrings.dailyInspiration,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                FutureBuilder<bool>(
                  future: Future.value(
                    SharedPreferencesService.getDailyNotificationEnabled(),
                  ),
                  builder: (context, snapshot) {
                    final isEnabled = snapshot.data ?? false;
                    return SwitchListTile(
                      title: const Text(AppStrings.dailyNotification),
                      subtitle: const Text('Receive daily quote notifications'),
                      secondary: Icon(Icons.notifications, color: accentColor),
                      value: isEnabled,
                      onChanged: (value) async {
                        await SharedPreferencesService.setDailyNotificationEnabled(
                          value,
                        );
                        if (value) {
                          final time =
                              SharedPreferencesService.getNotificationTime();
                          final quotesProvider = Provider.of<QuotesProvider>(
                            context,
                            listen: false,
                          );
                          if (quotesProvider.quoteOfTheDay != null) {
                            await NotificationService
                                .scheduleDailyQuoteNotification(
                              quotesProvider.quoteOfTheDay!,
                              time,
                            );
                          }
                        } else {
                          await NotificationService.cancelDailyQuoteNotification();
                        }
                        setState(() {});
                      },
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text(AppStrings.reminderTime),
                  subtitle: Text(
                    SharedPreferencesService.getNotificationTime(),
                  ),
                  leading: Icon(Icons.access_time, color: accentColor),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _selectNotificationTime(context),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    AppStrings.dailyNotificationDescription,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Support Section
          Text(
            AppStrings.support,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text(AppStrings.rateApp),
                  leading: Icon(Icons.star, color: Colors.amber),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Implement rate app
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text(AppStrings.shareWithFriends),
                  leading: Icon(Icons.share, color: accentColor),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Implement share
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // App Version
          Center(
            child: Text(
              '${AppStrings.version} ${AppConstants.appVersion} (Build ${AppConstants.appBuild})',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[500] : Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
