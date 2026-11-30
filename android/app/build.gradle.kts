import java.util.Properties

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave de assinatura do release: android/key.properties (fora do git, ver
// docs/ambiente-windows.md). Sem o arquivo, o devRelease cai na chave de debug;
// o prodRelease e o prodProfile falham (ver gradle.taskGraph abaixo).
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKey = keystoreProperties.getProperty("storeFile") != null

android {
    namespace = "br.com.oissac.listadacasa"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "br.com.oissac.listadacasa"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // dev e prod (ADR 0003): apps separados no mesmo celular, cada um com o
    // seu projeto Firebase (google-services.json em src/dev e src/prod).
    flavorDimensions += "ambiente"
    productFlavors {
        create("dev") {
            dimension = "ambiente"
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "Lista da Casa DEV"
        }
        create("prod") {
            dimension = "ambiente"
            manifestPlaceholders["appLabel"] = "Lista da Casa"
        }
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                if (hasReleaseKey) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")
        }
    }
}

// O APK da família (prodRelease) nunca sai com a chave de debug: o Android
// recusaria depois instalar por cima a versão assinada com a chave de verdade.
gradle.taskGraph.whenReady {
    val prodNaoDebug = allTasks.any {
        it.name.contains("ProdRelease") || it.name.contains("ProdProfile")
    }
    if (!hasReleaseKey && prodNaoDebug) {
        throw GradleException(
            "Build prod (release/profile) sem android/key.properties: crie a keystore de release (docs/ambiente-windows.md).",
        )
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
