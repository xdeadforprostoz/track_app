import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// грузим key.properties (если он есть)
val keystoreProperties = Properties().apply {
    val keystorePropertiesFile = rootProject.file("key.properties")
    if (keystorePropertiesFile.exists()) {
        load(FileInputStream(keystorePropertiesFile))
    }
}

android {
    namespace = "com.example.track_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.track_app"
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // ✅ правильный signingConfigs для Kotlin DSL
    signingConfigs {
        create("release") {
            // все значения берём из android/key.properties
            val storeFilePath = keystoreProperties["storeFile"] as String?

            if (storeFilePath != null) {
                storeFile = file(storeFilePath)
            }

            storePassword = (keystoreProperties["storePassword"] ?: "") as String
            keyAlias = (keystoreProperties["keyAlias"] ?: "") as String
            keyPassword = (keystoreProperties["keyPassword"] ?: "") as String
        }
    }

    buildTypes {
        // debug оставляем дефолтным
        getByName("debug") {
            // тут можно добавить что-то своё, если надо
        }

        getByName("release") {
            // 🔐 используем release-подпись
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
            // если у тебя есть proguard-файлы – добавь сюда proguardFiles(...)
        }
    }
}

flutter {
    source = "../.."
}
