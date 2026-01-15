# QuoteVault

A beautiful Flutter application for collecting, organizing, and sharing inspirational quotes. Built with Flutter, Supabase, and modern mobile development practices.

## Features

### 1. Authentication & User Accounts ✅
- Sign up with email/password
- Login/logout functionality
- Password reset flow
- User profile screen (name, avatar)
- Session persistence (stay logged in)

### 2. Quote Browsing & Discovery ✅
- Home feed displaying quotes (paginated/infinite scroll)
- Browse quotes by category (Motivation, Love, Success, Wisdom, Humor)
- Search quotes by keyword
- Search/filter by author
- Pull-to-refresh functionality
- Loading states and empty states handled gracefully

### 3. Favorites & Collections ✅
- Save quotes to favorites (heart/bookmark)
- View all favorited quotes in a dedicated screen
- Create custom collections (e.g., "Morning Motivation", "Work Quotes")
- Add/remove quotes from collections
- Cloud sync — favorites persist across devices when logged in

### 4. Daily Quote & Notifications ✅
- "Quote of the Day" prominently displayed on home screen
- Quote of the day changes daily (server-side logic)
- Local push notification for daily quote
- User can set preferred notification time in settings

### 5. Sharing & Export ✅
- Share quote as text via system share sheet
- Generate shareable quote card (quote + author on styled background)
- Save quote card as image to device
- At least 3 different card styles/templates to choose from

### 6. Personalization & Settings ✅
- Dark mode / Light mode toggle
- At least 2 additional themes or accent colors (Indigo, Teal, Purple)
- Font size adjustment for quotes
- Settings persist locally and sync to user profile

### 7. Widget (iOS/Android) ⚠️
- Home screen widget displaying current quote of the day
- Widget updates daily
- Tapping widget opens the app to that quote
- *Note: Widget implementation requires platform-specific setup*

### 8. Code Quality & Architecture ✅
- Clean project structure (separation of concerns)
- Consistent naming conventions
- No hardcoded strings (use constants/localization)
- Error handling throughout
- README with clear setup instructions

## Prerequisites

- Flutter SDK (3.10.7 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- Supabase account (free tier works fine)

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd quoteproject
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Setup Supabase

1. Create a new project at [supabase.com](https://supabase.com)
2. Go to Project Settings > API
3. Copy your Project URL and anon/public key
4. Open `lib/constants/app_constants.dart`
5. Replace the placeholder values:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_URL';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

### 4. Setup Database

1. In your Supabase project, go to SQL Editor
2. Run the schema file: `database/schema.sql`
3. Run the seed data file: `database/seed_quotes.sql` (or use the Supabase dashboard to import)

Alternatively, you can use the Supabase CLI:
```bash
supabase db push
```

### 5. Configure Notifications (Optional)

For local notifications to work:

**Android:**
- No additional setup required

**iOS:**
- Add notification permissions in `ios/Runner/Info.plist`:
```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>
```

### 6. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── constants/          # App constants and strings
├── models/             # Data models (Quote, UserProfile, Collection)
├── providers/          # State management (Provider pattern)
├── screens/            # UI screens
│   ├── auth/          # Authentication screens
│   ├── home/          # Home screen
│   ├── favorites/     # Favorites screen
│   ├── collections/   # Collections screens
│   ├── profile/        # Profile screen
│   ├── settings/      # Settings screen
│   └── quote_detail/   # Quote detail screen
├── services/           # Business logic and API calls
├── widgets/            # Reusable widgets
└── main.dart          # App entry point
```

## Key Technologies

- **Flutter**: UI framework
- **Supabase**: Backend (Auth + Database)
- **Provider**: State management
- **Google Fonts**: Typography
- **Shared Preferences**: Local storage
- **Flutter Local Notifications**: Push notifications
- **Screenshot**: Image generation for quote cards

## Database Schema

The app uses the following main tables:
- `quotes`: Stores all quotes
- `user_profiles`: User profile information
- `user_favorites`: User's favorite quotes
- `collections`: User-created collections

See `database/schema.sql` for full schema details.

## Configuration

### Supabase Configuration

Update `lib/constants/app_constants.dart` with your Supabase credentials:

```dart
static const String supabaseUrl = 'https://your-project.supabase.co';
static const String supabaseAnonKey = 'your-anon-key';
```

### Theme Configuration

The app supports:
- Light/Dark mode
- Three accent colors: Indigo, Teal, Purple
- Adjustable font sizes (14-28px)

## Troubleshooting

### Supabase Connection Issues
- Verify your Supabase URL and anon key are correct
- Check that Row Level Security (RLS) policies are set up correctly
- Ensure the database schema has been applied

### Notification Issues
- For Android: Check notification permissions in device settings
- For iOS: Ensure notification permissions are granted

### Build Issues
- Run `flutter clean` and `flutter pub get`
- Ensure all dependencies are compatible with your Flutter version

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please open an issue on the GitHub repository.

---

**Note**: Remember to replace the Supabase credentials in `app_constants.dart` before running the app. The app will not function without proper Supabase configuration.
