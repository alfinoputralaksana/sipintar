# Script PowerShell khusus untuk build Android di Windows
# Pastikan Flutter sudah terinstall dan dikonfigurasi

Write-Host "🚀 Starting Android build process for Sipintar app..." -ForegroundColor Green

# Clean project
Write-Host "🧹 Cleaning project..." -ForegroundColor Yellow
flutter clean

# Get dependencies
Write-Host "📦 Getting dependencies..." -ForegroundColor Yellow
flutter pub get

# Generate icons
Write-Host "🎨 Generating app icons..." -ForegroundColor Yellow
flutter pub run flutter_launcher_icons

# Build Android APK Release
Write-Host "🤖 Building Android APK Release..." -ForegroundColor Yellow
flutter build apk --release

# Check if build was successful
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Android build successful!" -ForegroundColor Green
    Write-Host "📱 APK location: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Cyan
    
    # Check if APK file exists
    $apkPath = "build/app/outputs/flutter-apk/app-release.apk"
    if (Test-Path $apkPath) {
        $fileSize = (Get-Item $apkPath).Length / 1MB
        Write-Host "📊 APK Size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Green
    }
} else {
    Write-Host "❌ Android build failed!" -ForegroundColor Red
    Write-Host "💡 Check the error messages above for troubleshooting" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "🎉 Android build process completed!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Summary:" -ForegroundColor White
Write-Host "- Android APK: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Cyan
Write-Host "- For iOS build, you need macOS with Xcode" -ForegroundColor Yellow
