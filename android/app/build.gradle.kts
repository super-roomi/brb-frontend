import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Firebase Cloud Messaging (must be after the Android/Kotlin plugins).
    id("com.google.gms.google-services")
}

// Release signing: android/key.properties holds the upload-keystore credentials.
// The file is gitignored — see android/key.properties.example and
// docs in PLAY_STORE_RELEASE.md for how to (re)create it.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// The applicationId (the package name Play identifies the app by) can be
// overridden at build time WITHOUT editing source. The Play Console listing
// uses "com.maqast.maqast" while the default here stays the original id, so a
// release build just sets the env var:
//   APP_ID=com.maqast.maqast flutter build appbundle --release
// (google-services.json already has a client for both ids, so FCM builds either
// way.) A -PappId=... Gradle property also works for direct ./gradlew builds.
val appId = System.getenv("APP_ID")
    ?: (project.findProperty("appId") as String?)
    ?: "com.barberapp.barber_mobile"

android {
    namespace = "com.barberapp.barber_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Defaults to com.barberapp.barber_mobile; override with the APP_ID env
        // var (see top of file) e.g. for the com.maqast.maqast Play build.
        applicationId = appId
        // minSdk 24 (Android 7.0) comes from the Flutter default and satisfies
        // every plugin in use (flutter_secure_storage needs 23+).
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Signed with the upload keystore when android/key.properties exists;
            // falls back to debug keys so `flutter run --release` still works on
            // machines without the keystore. Play uploads MUST use the keystore.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8 code + resource shrinking for the smallest release binary.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

flutter {
    source = "../.."
}
