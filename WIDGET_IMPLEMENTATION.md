# Home Screen Widget Implementation Guide

This guide explains how to implement the home screen widget for iOS and Android.

## Overview

The widget displays the current "Quote of the Day" and updates daily. Tapping the widget opens the app to that quote.

## Android Widget Implementation

### 1. Add Dependencies

The `home_widget` package is already included in `pubspec.yaml`. For Android, you'll also need to configure the native side.

### 2. Android Configuration

1. Create `android/app/src/main/res/xml/home_widget_provider_info.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="110dp"
    android:minHeight="110dp"
    android:updatePeriodMillis="86400000"
    android:initialLayout="@layout/widget_layout"
    android:description="@string/widget_description">
</appwidget-provider>
```

2. Create `android/app/src/main/res/layout/widget_layout.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:padding="8dp"
    android:background="@android:color/white">
    
    <TextView
        android:id="@+id/widget_quote"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:text="Quote of the Day"
        android:textSize="14sp"
        android:textColor="@android:color/black"
        android:gravity="center"/>
        
    <TextView
        android:id="@+id/widget_author"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:text="Author"
        android:textSize="12sp"
        android:textColor="@android:color/darker_gray"
        android:gravity="center"
        android:layout_marginTop="4dp"/>
</LinearLayout>
```

3. Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<receiver android:name=".HomeWidgetProvider" android:exported="false">
    <intent-filter>
        <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
    </intent-filter>
    <meta-data
        android:name="android.appwidget.provider"
        android:resource="@xml/home_widget_provider_info" />
</receiver>
```

### 3. Flutter Widget Service

Create `lib/services/widget_service.dart`:
```dart
import 'package:home_widget/home_widget.dart';
import '../models/quote.dart';

class WidgetService {
  static Future<void> updateWidget(Quote quote) async {
    await HomeWidget.saveWidgetData<String>('quote_text', quote.text);
    await HomeWidget.saveWidgetData<String>('quote_author', quote.author);
    await HomeWidget.updateWidget(
      name: 'HomeWidgetProvider',
      androidName: 'HomeWidgetProvider',
    );
  }
}
```

## iOS Widget Implementation

### 1. Create Widget Extension

1. In Xcode, go to File > New > Target
2. Select "Widget Extension"
3. Name it "QuoteVaultWidget"

### 2. Widget Code

In the widget extension, create `QuoteVaultWidget.swift`:
```swift
import WidgetKit
import SwiftUI

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: Quote
}

struct QuoteProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(date: Date(), quote: Quote(text: "Loading...", author: "Author"))
    }
    
    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> ()) {
        let entry = QuoteEntry(date: Date(), quote: getQuoteOfTheDay())
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> ()) {
        let entry = QuoteEntry(date: Date(), quote: getQuoteOfTheDay())
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
    
    func getQuoteOfTheDay() -> Quote {
        // Fetch from UserDefaults or App Group
        // This should match the quote shown in the app
        return Quote(text: "Sample quote", author: "Author")
    }
}

struct QuoteVaultWidgetEntryView: View {
    var entry: QuoteProvider.Entry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.quote.text)
                .font(.body)
                .lineLimit(3)
            Text("— \(entry.quote.author)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

@main
struct QuoteVaultWidget: Widget {
    let kind: String = "QuoteVaultWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteVaultWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Quote of the Day")
        .description("Displays today's inspirational quote.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
```

### 3. App Group Setup

1. Enable App Groups in both the main app and widget extension
2. Use the same App Group identifier for both
3. Share data via UserDefaults with the App Group suite name

### 4. Update Widget from Flutter

Use `home_widget` package to update widget data:
```dart
await HomeWidget.saveWidgetData<String>('quote_text', quote.text);
await HomeWidget.saveWidgetData<String>('quote_author', quote.author);
await HomeWidget.updateWidget();
```

## Testing

1. Build and run the app
2. Add the widget to the home screen
3. Verify it displays the current quote of the day
4. Test that tapping opens the app

## Notes

- Widget updates are limited by system constraints (Android: every 30 minutes minimum, iOS: based on timeline policy)
- For real-time updates, use background tasks or push notifications
- Widget data should be stored in shared storage (UserDefaults with App Group on iOS, SharedPreferences on Android)

## Resources

- [Flutter home_widget package](https://pub.dev/packages/home_widget)
- [Android App Widgets Guide](https://developer.android.com/guide/topics/appwidgets)
- [iOS WidgetKit Documentation](https://developer.apple.com/documentation/widgetkit)
