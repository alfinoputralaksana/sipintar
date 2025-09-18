#!/bin/bash

# Script untuk build Android dan iOS
# Pastikan Flutter sudah terinstall dan dikonfigurasi

echo "🚀 Starting build process for Sipintar app..."

# Clean project
echo "🧹 Cleaning project..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Generate icons
echo "🎨 Generating app icons..."
flutter pub run flutter_launcher_icons

# Build Android
echo "🤖 Building Android..."
flutter build apk --release

# Check if build was successful
if [ $? -eq 0 ]; then
    echo "✅ Android build successful!"
    echo "📱 APK location: build/app/outputs/flutter-apk/app-release.apk"
else
    echo "❌ Android build failed!"
    exit 1
fi

# Build iOS (only on macOS)
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "🍎 Building iOS..."
    flutter build ios --release
    
    if [ $? -eq 0 ]; then
        echo "✅ iOS build successful!"
        echo "📱 iOS app location: build/ios/archive/Runner.xcarchive"
    else
        echo "❌ iOS build failed!"
        exit 1
    fi
else
    echo "⚠️  Skipping iOS build (not on macOS)"
fi

echo "🎉 Build process completed!"
echo ""
echo "📋 Summary:"
echo "- Android APK: build/app/outputs/flutter-apk/app-release.apk"
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "- iOS Archive: build/ios/archive/Runner.xcarchive"
fi
