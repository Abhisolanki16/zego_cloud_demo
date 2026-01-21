# Home Screen Widget Setup Guide

This guide explains how to set up the calendar home screen widget for both Android and iOS.

## Android Setup

The Android widget is already configured using Glance App Widget. The widget receiver is set up in:
- `android/app/src/main/kotlin/MyGlanceWidgetReceiver.kt`
- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/res/xml/glance_widget_info.xml`

### To add the widget:
1. Long press on the home screen
2. Select "Widgets"
3. Find "zego_cloud_demo" or "Calendar Widget"
4. Drag it to your home screen

## iOS Setup

iOS widgets require a WidgetKit Extension target to be added in Xcode. Follow these steps:

### Step 1: Open Xcode Project
```bash
cd ios
open Runner.xcworkspace
```

### Step 2: Add Widget Extension Target
1. In Xcode, go to **File > New > Target**
2. Select **Widget Extension**
3. Name it "CalendarWidgetExtension"
4. Make sure "Include Configuration Intent" is **unchecked**
5. Click **Finish** and **Activate** the scheme

### Step 3: Configure App Group
1. Select the **Runner** target
2. Go to **Signing & Capabilities**
3. Click **+ Capability**
4. Add **App Groups**
5. Create/select group: `group.com.example.zego_cloud_demo`
6. Repeat for the **CalendarWidgetExtension** target

### Step 4: Add Widget Files
1. Copy `ios/WidgetExtension/CalendarWidget.swift` to your Widget Extension target folder
2. Copy `ios/WidgetExtension/Info.plist` to your Widget Extension target folder
3. In Xcode, add these files to the Widget Extension target (not the Runner target)

### Step 5: Update Widget Extension Info.plist
Replace the auto-generated Info.plist in the Widget Extension with the provided one, or ensure it has:
- `NSExtensionPointIdentifier` set to `com.apple.widgetkit-extension`

### Step 6: Build and Run
1. Select the **CalendarWidgetExtension** scheme
2. Build the project
3. Run the app on a device or simulator
4. Long press on the home screen and tap the **+** button
5. Search for your app and add the widget

## Testing the Widget

The widget updates automatically when you call:
```dart
await HomeScreenWidget.updateCalendarWidget();
```

You can also see a preview in your Flutter app using:
```dart
HomeScreenWidget.getPreviewWidget()
```

## Troubleshooting

### Android
- Make sure `minSdk` is at least 21 (Android 5.0)
- Check that Glance dependencies are added in `build.gradle.kts`
- Verify the widget receiver is registered in `AndroidManifest.xml`

### iOS
- Ensure App Groups are configured for both Runner and Widget Extension
- Check that the Widget Extension target is included in the build
- Verify the shared UserDefaults suite name matches: `group.com.example.zego_cloud_demo`
- Make sure iOS deployment target is at least iOS 14.0 (required for WidgetKit)

## Notes

- The widget updates automatically every hour on iOS
- Android widgets update when `updateCalendarWidget()` is called
- Both platforms use shared preferences/UserDefaults to store widget data
- The app group ID must match between Flutter code and native code

