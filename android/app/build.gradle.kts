import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use(keystoreProperties::load)
}

val signingPropertyNames = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
val hasAllSigningProperties = signingPropertyNames.all { name ->
    !keystoreProperties.getProperty(name).isNullOrBlank()
}
val releaseStoreFile = keystoreProperties.getProperty("storeFile")
    ?.takeIf(String::isNotBlank)
    ?.let { rootProject.file(it) }
val releaseSigningConfigured = hasAllSigningProperties && releaseStoreFile?.isFile == true

if (keystorePropertiesFile.exists()) {
    require(hasAllSigningProperties) {
        "android/key.properties must define storeFile, storePassword, keyAlias, and keyPassword."
    }
    require(releaseStoreFile?.isFile == true) {
        "The storeFile configured in android/key.properties does not exist."
    }
}

if (!releaseSigningConfigured) {
    logger.lifecycle(
        "Release signing is not configured; this build will use the debug key and is not distributable."
    )
}

android {
    namespace = "pe.edu.unsaac.wallet_unsaac"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        create("release") {
            if (releaseSigningConfigured) {
                storeFile = releaseStoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "pe.edu.unsaac.wallet_unsaac"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = if (releaseSigningConfigured) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
