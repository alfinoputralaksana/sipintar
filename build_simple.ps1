# Script build Android sederhana untuk testing
Write-Host "🚀 Memulai build Android sederhana..." -ForegroundColor Green

# Clean dan get dependencies
flutter clean
flutter pub get

# Build APK sederhana
Write-Host "🔨 Building APK..." -ForegroundColor Yellow
flutter build apk --release

Write-Host "✅ Build selesai!" -ForegroundColor Green
Write-Host "📁 APK tersedia di:" -ForegroundColor Cyan
Get-ChildItem "build\app\outputs\flutter-apk" -Filter "*.apk" | ForEach-Object {
    Write-Host "   $($_.FullName)" -ForegroundColor White
}
