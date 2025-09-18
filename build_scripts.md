# Build Scripts untuk Android dan iOS

## Prerequisites

### Android
- Android Studio terinstall
- Android SDK terinstall
- Flutter SDK terinstall
- Java JDK 11 atau lebih baru

### iOS
- Xcode terinstall (hanya di macOS)
- iOS Simulator atau device iOS
- Apple Developer Account (untuk deployment)

## Build Commands

### Android

```bash
# Clean project
flutter clean

# Get dependencies
flutter pub get

# Generate icons
flutter pub run flutter_launcher_icons

# Build APK Debug
flutter build apk --debug

# Build APK Release
flutter build apk --release

# Build App Bundle (untuk Google Play Store)
flutter build appbundle --release

# Run di device/emulator
flutter run -d android
```

### iOS

```bash
# Clean project
flutter clean

# Get dependencies
flutter pub get

# Generate icons
flutter pub run flutter_launcher_icons

# Build iOS Debug
flutter build ios --debug

# Build iOS Release
flutter build ios --release

# Run di simulator
flutter run -d ios

# Run di device iOS
flutter run -d <device-id>
```

## Troubleshooting

### Android Issues
1. **Gradle sync failed**: Jalankan `flutter clean` dan `flutter pub get`
2. **Permission denied**: Pastikan semua permission sudah ditambahkan di AndroidManifest.xml
3. **Build failed**: Cek versi SDK dan dependencies

### iOS Issues
1. **Code signing**: Pastikan Apple Developer Account sudah dikonfigurasi
2. **Permission denied**: Pastikan semua permission sudah ditambahkan di Info.plist
3. **Build failed**: Cek versi Xcode dan iOS deployment target

## Notes
- Pastikan semua dependencies di pubspec.yaml kompatibel dengan Android dan iOS
- Test aplikasi di device fisik untuk memastikan semua fitur berfungsi
- Untuk production, gunakan build release dengan signing yang proper
