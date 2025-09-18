# Build Instructions - Sipintar App

## 📱 Platform Support
- ✅ Android (API 21+)
- ✅ iOS (iOS 12.0+)

## 🛠️ Prerequisites

### For Android Build
- Flutter SDK (latest stable)
- Android Studio
- Android SDK (API 21+)
- Java JDK 11+
- Android device or emulator

### For iOS Build
- macOS (required)
- Xcode (latest stable)
- iOS Simulator or physical device
- Apple Developer Account (for App Store deployment)

## 🚀 Quick Build Commands

### Using Scripts (Recommended)

**On macOS/Linux:**
```bash
chmod +x build.sh
./build.sh
```

**On Windows:**
```powershell
.\build.ps1
```

### Manual Build

**Android:**
```bash
flutter clean
flutter pub get
flutter pub run flutter_launcher_icons
flutter build apk --release
```

**iOS:**
```bash
flutter clean
flutter pub get
flutter pub run flutter_launcher_icons
flutter build ios --release
```

## 📋 Build Outputs

### Android
- **APK Debug**: `build/app/outputs/flutter-apk/app-debug.apk`
- **APK Release**: `build/app/outputs/flutter-apk/app-release.apk`
- **App Bundle**: `build/app/outputs/bundle/release/app-release.aab`

### iOS
- **Archive**: `build/ios/archive/Runner.xcarchive`
- **IPA**: Generated through Xcode

## 🔧 Configuration Files

### Android
- `android/app/build.gradle.kts` - Build configuration
- `android/app/src/main/AndroidManifest.xml` - Permissions and app config
- `android/build.gradle.kts` - Project-level config

### iOS
- `ios/Runner/Info.plist` - App permissions and config
- `ios/Runner.xcodeproj/project.pbxproj` - Xcode project config

## 🐛 Troubleshooting

### Common Android Issues
1. **Gradle sync failed**
   ```bash
   flutter clean
   flutter pub get
   cd android && ./gradlew clean && cd ..
   ```

2. **Permission denied**
   - Check `AndroidManifest.xml` for required permissions
   - Ensure runtime permissions are handled in code

3. **Build failed**
   - Check SDK versions in `build.gradle.kts`
   - Verify all dependencies are compatible

### Common iOS Issues
1. **Code signing errors**
   - Configure Apple Developer Account in Xcode
   - Set up proper provisioning profiles

2. **Permission denied**
   - Check `Info.plist` for required permission descriptions
   - Ensure runtime permissions are handled in code

3. **Build failed**
   - Check iOS deployment target
   - Verify Xcode version compatibility

## 📦 Dependencies

All dependencies in `pubspec.yaml` are compatible with both Android and iOS:
- `supabase_flutter` - Backend services
- `image_picker` - Camera and gallery access
- `shared_preferences` - Local storage
- `cached_network_image` - Image caching
- And more...

## 🔐 Security Notes

- App uses Supabase for backend services
- Image uploads are handled securely
- Local data is stored using SharedPreferences
- Network requests use HTTPS

## 📱 Testing

### Android Testing
```bash
flutter run -d android
```

### iOS Testing
```bash
flutter run -d ios
```

### Device List
```bash
flutter devices
```

## 🚀 Deployment

### Android Play Store
1. Build app bundle: `flutter build appbundle --release`
2. Upload to Google Play Console
3. Configure signing for production

### iOS App Store
1. Build archive: `flutter build ios --release`
2. Open in Xcode: `open ios/Runner.xcworkspace`
3. Archive and upload through Xcode

## 📞 Support

If you encounter build issues:
1. Check Flutter doctor: `flutter doctor`
2. Verify platform setup
3. Check dependency compatibility
4. Review error logs carefully
