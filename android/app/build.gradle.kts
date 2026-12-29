import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The words given when building: the same for the Dart code and for the manifest. A switch is off when it is not said.
val words = (project.findProperty("dart-defines") as String?).orEmpty().split(",").filter { it.isNotEmpty() }
    .map { String(Base64.getDecoder().decode(it)) }

// « Partager » (T197, docs/ARCHITECTURE.md).
val shareIn = "HYDRA_SHARE_IN=true" in words

// The version tried by hand (T368, docs/TEST-VERSION.md): its own name and its own place, beside the real app.
val testVersion = "HYDRA_TEST=true" in words

// The key that signs, never in the repository. Without it: the key of this computer, and a new version does not go over the old one.
val keyFile: String? = System.getenv("HYDRA_KEY_FILE")?.takeIf { it.isNotEmpty() }

android {
    namespace = "com.hydra.hydra_v0"
    compileSdk = 37 // asked by flutter_local_notifications; changes nothing on the phone
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (java.time desugaring).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.hydra.hydra_v0"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["shareIn"] = shareIn.toString()
        manifestPlaceholders["appName"] = if (testVersion) "HYDRA ESSAI" else "HYDRA Terrain"
        if (testVersion) applicationIdSuffix = ".essai"
    }

    signingConfigs {
        if (keyFile != null) {
            create("given") {
                storeFile = file(keyFile)
                storePassword = System.getenv("HYDRA_KEY_PASSWORD")
                keyAlias = "hydra"
                keyPassword = System.getenv("HYDRA_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (keyFile != null) "given" else "debug")
        }
    }
}

dependencies {
    implementation("androidx.annotation:annotation:1.8.2")
    // Required by flutter_local_notifications for java.time desugaring.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

kotlin {
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
