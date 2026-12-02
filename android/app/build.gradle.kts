plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingValues = listOf(
    "CODLIVO_ANDROID_KEYSTORE",
    "CODLIVO_ANDROID_STORE_PASSWORD",
    "CODLIVO_ANDROID_KEY_ALIAS",
    "CODLIVO_ANDROID_KEY_PASSWORD",
).associateWith { System.getenv(it)?.takeUnless(String::isBlank) }

val productionSigning = signingValues.values.any { it != null }
require(!productionSigning || signingValues.values.all { it != null }) {
    "Configure all four CODLIVO_ANDROID signing environment variables together."
}

android {
    namespace = "org.codlivo.snake"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "org.codlivo.snake"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (productionSigning) {
            create("production") {
                storeFile = file(signingValues.getValue("CODLIVO_ANDROID_KEYSTORE")!!)
                storePassword = signingValues.getValue("CODLIVO_ANDROID_STORE_PASSWORD")
                keyAlias = signingValues.getValue("CODLIVO_ANDROID_KEY_ALIAS")
                keyPassword = signingValues.getValue("CODLIVO_ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (productionSigning) "production" else "debug",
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
