import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Persistent release signing identity. key.properties lives OUTSIDE the repo
// ($GOLPOAI_KEY_PROPERTIES or ~/.golpoai-signing/key.properties) and must never
// be regenerated, otherwise installed apps can no longer be updated.
val keyPropertiesFile = file(
    System.getenv("GOLPOAI_KEY_PROPERTIES")
        ?: "${System.getProperty("user.home")}/.golpoai-signing/key.properties"
)
val keyProperties = Properties().apply {
    if (keyPropertiesFile.exists()) FileInputStream(keyPropertiesFile).use { load(it) }
}

android {
    namespace = "com.golpoai.app"
    // Some plugins (flutter_local_notifications, androidx.core 1.19) require compiling against API 37.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (v10+).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.golpoai.app"
        // FFmpegKit (ffmpeg_kit_flutter_new_min_gpl) requires API 24+.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // versionCode / versionName come from pubspec.yaml (version: X.Y.Z+code).
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyPropertiesFile.exists()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Falls back to debug signing only on machines without the release
            // key (tools/release.sh rejects debug-signed APKs).
            signingConfig = if (keyPropertiesFile.exists()) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
