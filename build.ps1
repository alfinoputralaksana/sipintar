# Script PowerShell untuk build Android dan iOS di Windows
# Pastikan Flutter sudah terinstall dan dikonfigurasi

Write-Host "🚀 Starting build process for Sipintar app..." -ForegroundColor Green

# Clean project
Write-Host "🧹 Cleaning project..." -ForegroundColor Yellow
flutter clean

# Get dependencies
Write-Host "📦 Getting dependencies..." -ForegroundColor Yellow
flutter pub get

# Generate icons
Write-Host "🎨 Generating app icons..." -ForegroundColor Yellow
flutter pub run flutter_launcher_icons

# Build Android
Write-Host "🤖 Building Android..." -ForegroundColor Yellow
flutter build apk --release

# Check if build was successful
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Android build successful!" -ForegroundColor Green
    Write-Host "📱 APK location: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Cyan
} else {
    Write-Host "❌ Android build failed!" -ForegroundColor Red
    exit 1
}

# Build iOS (only if on macOS via WSL or similar)
Write-Host "⚠️  iOS build skipped (Windows detected)" -ForegroundColor Yellow
Write-Host "💡 To build iOS, use macOS or run this script on macOS" -ForegroundColor Cyan
Write-Host "💡 For now, let's build Android only" -ForegroundColor Cyan

Write-Host "🎉 Build process completed!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Summary:" -ForegroundColor White
Write-Host "- Android APK: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Cyan
Write-Host "- iOS: Requires macOS" -ForegroundColor Yellow
