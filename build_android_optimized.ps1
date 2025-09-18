# Script build Android yang dioptimalkan untuk kompatibilitas
# Pastikan Flutter dan Android SDK sudah terinstall

Write-Host "🚀 Memulai build Android yang dioptimalkan..." -ForegroundColor Green

# Clean project terlebih dahulu
Write-Host "🧹 Membersihkan project..." -ForegroundColor Yellow
flutter clean

# Get dependencies
Write-Host "📦 Mengambil dependencies..." -ForegroundColor Yellow
flutter pub get

# Set environment variables untuk build yang lebih stabil
$env:FLUTTER_BUILD_NUMBER = Get-Date -Format "yyyyMMddHHmm"
$env:FLUTTER_VERSION = "1.1.0"

# Build APK dengan konfigurasi yang dioptimalkan
Write-Host "🔨 Building APK..." -ForegroundColor Yellow
flutter build apk --release --target-platform android-arm64,android-arm,android-x64

# Build APK split untuk berbagai arsitektur
Write-Host "🔨 Building APK split untuk berbagai arsitektur..." -ForegroundColor Yellow
flutter build apk --release --split-per-abi

# Build App Bundle (AAB) untuk Google Play Store
Write-Host "📱 Building App Bundle..." -ForegroundColor Yellow
flutter build appbundle --release

# Cek hasil build
Write-Host "✅ Build selesai!" -ForegroundColor Green
Write-Host "📁 APK files tersedia di:" -ForegroundColor Cyan
Get-ChildItem "build\app\outputs\flutter-apk" -Filter "*.apk" | ForEach-Object {
    Write-Host "   $($_.FullName)" -ForegroundColor White
}

Write-Host "📁 App Bundle tersedia di:" -ForegroundColor Cyan
Get-ChildItem "build\app\outputs\bundle\release" -Filter "*.aab" | ForEach-Object {
    Write-Host "   $($_.FullName)" -ForegroundColor White
}

Write-Host "🎉 Build berhasil! Aplikasi siap untuk diinstall di berbagai versi Android." -ForegroundColor Green
Write-Host "📱 Minimum Android: 5.0 (API 21)" -ForegroundColor Cyan
Write-Host "🔧 Build SDK: 35 (Android 15)" -ForegroundColor Cyan
Write-Host "🎯 Target SDK: 34 (Android 14)" -ForegroundColor Cyan
