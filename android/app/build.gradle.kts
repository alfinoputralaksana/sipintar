import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.sipintar"
    compileSdk = 36 // Update ke SDK 36 untuk kompatibilitas dengan plugin terbaru
    ndkVersion = "27.0.12077973" // Update ke NDK 27 untuk kompatibilitas dengan plugin terbaru

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.sipintar"
        minSdk = flutter.minSdkVersion // Naikkan ke API 21 untuk menghindari warning Flutter
        targetSdk = 34 // Target SDK tetap di 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Konfigurasi untuk mencegah crash dan mendukung device lama
        multiDexEnabled = true
        
        // Konfigurasi untuk mendukung arsitektur yang berbeda
        ndk {
            abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86", "x86_64")
        }
        
        // Tambahkan konfigurasi untuk device dengan RAM rendah
        vectorDrawables.useSupportLibrary = true
    }

    // Konfigurasi signing untuk release: baca dari key.properties jika ada
    signingConfigs {
        // release keystore optional; jika tidak ada akan fallback ke debug
        create("release") {
            val keystoreProperties = Properties()
            val keystorePropertiesFile = rootProject.file("key.properties")
            if (keystorePropertiesFile.exists()) {
                keystoreProperties.load(FileInputStream(keystorePropertiesFile))
                val storeFilePath = keystoreProperties["storeFile"] as String?
                if (!storeFilePath.isNullOrBlank()) {
                    storeFile = file(storeFilePath)
                }
                storePassword = (keystoreProperties["storePassword"] as String?) ?: ""
                keyAlias = (keystoreProperties["keyAlias"] as String?) ?: ""
                keyPassword = (keystoreProperties["keyPassword"] as String?) ?: ""
            }
        }
    }

    buildTypes {
        release {
            // Gunakan release keystore jika tersedia, kalau tidak fallback ke debug agar build tetap jalan
            val hasReleaseKeystore = rootProject.file("key.properties").exists()
            signingConfig = signingConfigs.getByName(if (hasReleaseKeystore) "release" else "debug")
            
            // Konfigurasi untuk release build yang lebih stabil
            isMinifyEnabled = false
            isShrinkResources = false
            isDebuggable = false
            
            // Tambahkan proguard rules untuk release
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
        
        debug {
            isDebuggable = true
            isMinifyEnabled = false
        }
    }
    
    // Konfigurasi untuk menangani error dan konflik
    packaging {
        resources {
            pickFirsts += setOf("**/libc++_shared.so", "**/libjsc.so")
            excludes += setOf(
                "META-INF/DEPENDENCIES",
                "META-INF/LICENSE",
                "META-INF/LICENSE.txt",
                "META-INF/license.txt",
                "META-INF/NOTICE",
                "META-INF/NOTICE.txt",
                "META-INF/notice.txt",
                "META-INF/ASL2.0",
                "META-INF/*.kotlin_module",
                "META-INF/proguard/**",
                "META-INF/versions/**"
            )
        }
    }
    
    // Tambahkan konfigurasi untuk lint
    lint {
        disable += "InvalidPackage"
        checkReleaseBuilds = false
        abortOnError = false
    }
    
    // dexOptions dihapus pada AGP 8+, gunakan konfigurasi default Gradle
}

flutter {
    source = "../.."
}

dependencies {
    // Dependency untuk multidex
    implementation("androidx.multidex:multidex:2.0.1")
    
    // Tambahkan dependency untuk kompatibilitas Android lama
    implementation("androidx.appcompat:appcompat:1.6.1")
    implementation("androidx.core:core:1.12.0")
    
    // Tambahkan dependency untuk mendukung fitur modern di device lama
    implementation("androidx.annotation:annotation:1.7.1")
}
