# QuoteVault Setup Checklist

Follow these steps to get QuoteVault up and running:

## ✅ Pre-Setup

- [ ] Flutter SDK installed (3.10.7+)
- [ ] Android Studio / Xcode installed
- [ ] Supabase account created

## 📦 Dependencies

- [x] Run `flutter pub get` (already done)
- [ ] Verify all packages installed correctly

## 🔧 Supabase Configuration

- [ ] Create new Supabase project at [supabase.com](https://supabase.com)
- [ ] Copy Project URL from Settings > API
- [ ] Copy anon/public key from Settings > API
- [ ] Update `lib/constants/app_constants.dart`:
  ```dart
  static const String supabaseUrl = 'YOUR_ACTUAL_URL';
  static const String supabaseAnonKey = 'YOUR_ACTUAL_KEY';
  ```

## 🗄️ Database Setup

- [ ] Open Supabase SQL Editor
- [ ] Run `database/schema.sql` to create tables
- [ ] Run `database/seed_quotes.sql` to add 100+ quotes
- [ ] Verify tables created in Supabase dashboard
- [ ] Verify quotes are in the database

## 📱 Platform Configuration

### Android
- [ ] No additional setup required for basic functionality
- [ ] For widgets: Follow `WIDGET_IMPLEMENTATION.md`

### iOS
- [ ] For notifications: Add to `ios/Runner/Info.plist`:
  ```xml
  <key>UIBackgroundModes</key>
  <array>
      <string>remote-notification</string>
  </array>
  ```
- [ ] For widgets: Follow `WIDGET_IMPLEMENTATION.md`

## 🚀 Running the App

- [ ] Uncomment Supabase initialization in `lib/main.dart` (or it will auto-detect)
- [ ] Run `flutter run` or use your IDE
- [ ] Test login/signup
- [ ] Test browsing quotes
- [ ] Test favorites (requires login)
- [ ] Test collections (requires login)
- [ ] Test settings and theme changes
- [ ] Test daily quote notification

## 🧪 Testing Checklist

### Authentication
- [ ] Sign up with new account
- [ ] Login with existing account
- [ ] Password reset flow
- [ ] Logout
- [ ] Session persistence (close and reopen app)

### Quotes
- [ ] View home feed
- [ ] Filter by category
- [ ] Search quotes
- [ ] Search by author
- [ ] Pull to refresh
- [ ] Infinite scroll/pagination
- [ ] View quote details

### Favorites
- [ ] Add quote to favorites
- [ ] Remove from favorites
- [ ] View favorites screen
- [ ] Favorites persist after logout/login

### Collections
- [ ] Create new collection
- [ ] Add quote to collection
- [ ] Remove quote from collection
- [ ] View collection details
- [ ] Delete collection

### Settings
- [ ] Toggle dark mode
- [ ] Change accent color
- [ ] Adjust font size
- [ ] Enable/disable daily notifications
- [ ] Set notification time
- [ ] Settings persist after app restart

### Sharing
- [ ] Share quote as text
- [ ] Generate quote card (3 styles)
- [ ] Save quote card as image

## 🐛 Troubleshooting

### Supabase Connection Issues
- Verify URL and key are correct
- Check RLS policies are set up
- Verify database schema is applied

### Build Errors
- Run `flutter clean`
- Run `flutter pub get`
- Check Flutter version compatibility

### Notification Issues
- Check device notification permissions
- Verify notification service initialization
- Check platform-specific setup

## 📝 Notes

- Widget implementation requires platform-specific native code (see `WIDGET_IMPLEMENTATION.md`)
- Some features require user authentication
- Daily quote updates based on day of year algorithm
- All user data syncs to Supabase when logged in

## ✨ Next Steps

After setup:
1. Customize app branding if needed
2. Add more quotes to database
3. Implement widget (optional)
4. Test on physical devices
5. Prepare for deployment

---

**Important**: The app will not function without proper Supabase configuration. Make sure to complete the Supabase setup steps before running the app.
