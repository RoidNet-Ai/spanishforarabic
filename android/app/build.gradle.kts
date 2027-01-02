import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing comes from android/key.properties, which the release workflow
// writes from the KEYSTORE_* secrets. The test is that the file exists AND
// carries a real password and alias: the workflow writes the file even when the
// secrets are empty, and an empty keystore kills the build at the signing step.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey: Boolean = if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
    val store = keystoreProperties.getProperty("storePassword").orEmpty()
    val alias = keystoreProperties.getProperty("keyAlias").orEmpty()
    store.isNotEmpty() && alias.isNotEmpty()
} else {
    false
}

// AdMob application id. The release workflow passes the real id from
// ADMOB_APP_ID_ANDROID. Without it the manifest gets Google's test publisher,
// which initialises cleanly and serves nothing because the Dart side refuses to
// request an ad without real unit ids. An empty value is not "no ads":
// MobileAdsInitProvider throws while the process starts and the app dies before
// any Dart runs.
val admobAppId: String =
    System.getenv("ADMOB_APP_ID_ANDROID")?.takeIf { it.isNotEmpty() }
        ?: "ca-app-pub-3940256099942544~3347511713"

android {
    namespace = "com.roidnet.spanishforarabic"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.roidnet.spanishforarabic"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AdMob application id: from the build environment, empty when unset
        // (ads stay off in that case, because no ad unit is configured).
        // The release workflow passes the real id from ADMOB_APP_ID_ANDROID.
        // Without it the manifest gets Google's test publisher, which
        // initialises cleanly and serves nothing because the Dart side refuses
        // to request an ad without real unit ids. An empty value is not "no
        // ads": MobileAdsInitProvider throws while the process starts and the
        // app dies before any Dart runs.
        manifestPlaceholders["admobAppId"] = admobAppId
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
