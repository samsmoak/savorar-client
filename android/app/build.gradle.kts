import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
var hasKeystore = false
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
    hasKeystore = true // Assume all required properties are present if the file exists
}

android {
    // Kotlin package namespace — clean Savorar branding for new code.
    namespace = "com.savorar.app"
    // applicationId stays on the legacy id below until Firebase console
    // registers a new app under com.savorar.app and regenerates
    // google-services.json + GoogleService-Info.plist. Until then,
    // changing this would break Google Sign-In + Firebase auth.
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        if (hasKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as? String ?: ""
                keyPassword = keystoreProperties["keyPassword"] as? String ?: ""
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as? String ?: ""
            }
        }
    }

    defaultConfig {
        applicationId = "com.aurago.savorar"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Maps API key is injected from local.properties (gitignored) or the
        // SAVORAR_MAPS_API_KEY env var. Never commit a literal key into source.
        val localProps = Properties().apply {
            val f = rootProject.file("local.properties")
            if (f.exists()) load(FileInputStream(f))
        }
        val mapsApiKey = (localProps.getProperty("SAVORAR_MAPS_API_KEY")
            ?: System.getenv("SAVORAR_MAPS_API_KEY")
            ?: "")
        manifestPlaceholders["MAPS_API_KEY"] = mapsApiKey
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            isShrinkResources = false
            // Default to debug signing if no keystore
            signingConfig = signingConfigs.getByName("debug")
            if (hasKeystore) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

flutter {
    source = "../.."
}
