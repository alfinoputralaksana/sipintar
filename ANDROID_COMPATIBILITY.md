# Android Compatibility Guide - Sipintar App

## Overview
Aplikasi Sipintar telah dioptimalkan untuk berjalan di berbagai versi Android, dari Android 5.0 (API 21) hingga Android 14 (API 34).

## Versi Android yang Didukung

### Minimum SDK: API 21 (Android 5.0 Lollipop)
- **Target**: Device Android modern dengan performa baik
- **Fitur**: Full functionality dengan optimasi performa
- **Memory**: Minimum 1GB RAM
- **Catatan**: Flutter tidak lagi mendukung API 19-20

### Recommended SDK: API 23+ (Android 6.0 Marshmallow)
- **Target**: Device Android dengan runtime permissions
- **Fitur**: Enhanced security dan permission handling
- **Memory**: 2GB+ RAM

### Target SDK: API 34 (Android 14)
- **Target**: Device Android terbaru
- **Fitur**: Latest features dan optimasi terbaru
- **Memory**: 3GB+ RAM

### Compile SDK: API 35 (Android 15)
- **Target**: Development dan build compatibility
- **Fitur**: Support untuk semua plugin terbaru
- **Catatan**: Hanya untuk build, tidak mempengaruhi runtime

## Fitur Kompatibilitas

### 1. MultiDex Support
- Mendukung aplikasi dengan method count > 64K
- Otomatis diinstall saat startup
- Compatible dengan semua versi Android

### 2. Permission Handling
- Runtime permissions untuk Android 6.0+
- Graceful fallback untuk Android lama
- Automatic permission request dengan user consent

### 3. UI Compatibility
- Responsive design untuk berbagai ukuran layar
- Vector drawables dengan support library
- Hardware acceleration untuk performa optimal

### 4. Memory Management
- Large heap support untuk device dengan RAM terbatas
- Efficient image caching
- Memory leak prevention

## Arsitektur yang Didukung

### ARM
- **armeabi-v7a**: Android 5.0+ (32-bit)
- **arm64-v8a**: Android 5.0+ (64-bit)

### x86
- **x86**: Android 5.0+ (32-bit Intel/AMD)
- **x86_64**: Android 5.0+ (64-bit Intel/AMD)

## Build Configuration

### Release Build
```bash
# Build APK untuk semua arsitektur
flutter build apk --release --target-platform android-arm64,android-arm,android-x64

# Build APK split (lebih kecil per device)
flutter build apk --release --split-per-abi

# Build App Bundle untuk Play Store
flutter build appbundle --release
```

### Debug Build
```bash
flutter build apk --debug
```

## Troubleshooting

### Common Issues

#### 1. Installation Failed
- Pastikan device mendukung minimum SDK (API 21)
- Cek available storage space
- Enable "Install from unknown sources"

#### 2. App Crashes on Startup
- Clear app data dan cache
- Restart device
- Update Android System WebView

#### 3. Performance Issues
- Close background apps
- Restart device
- Update Android OS jika memungkinkan

### Device-Specific Issues

#### Android 5.0-5.1
- Limited background processing
- May need manual permission grants
- WebView updates required

#### Android 6.0-7.1
- Runtime permissions
- Doze mode considerations
- Background app restrictions

#### Android 8.0+
- Background service limitations
- Notification channels
- Adaptive battery optimization

## Testing

### Recommended Test Devices
1. **Low-end**: Android 5.0, 1GB RAM
2. **Mid-range**: Android 6.0, 2GB RAM
3. **High-end**: Android 10+, 4GB+ RAM

### Test Scenarios
- Fresh install
- App update
- Background/foreground transitions
- Memory pressure situations
- Network connectivity changes

## Performance Optimization

### For Old Devices
- Disable animations
- Reduce image quality
- Minimize background processes
- Use lightweight themes

### For Modern Devices
- Enable all animations
- High-quality images
- Background sync
- Rich UI elements

## Security Considerations

### All Android Versions
- HTTPS for network requests
- Input validation
- Secure storage for sensitive data
- Regular security updates

### Android 6.0+
- Runtime permission model
- Scoped storage (Android 10+)
- Privacy-focused features

## Support

Jika mengalami masalah kompatibilitas:
1. Cek versi Android device
2. Review error logs
3. Test di device serupa
4. Contact development team

---

**Last Updated**: 2024-12-19
**Version**: 1.1.0
**Compatibility**: Android 5.0 - 14 (API 21-34)
**Build Compatibility**: Android 15 (API 35)
