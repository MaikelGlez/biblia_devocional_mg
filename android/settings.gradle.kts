pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

dependencyResolutionManagement {
    // 1. Cambiamos el modo para permitir que el plugin de Flutter añada sus repositorios
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        // 2. AÑADIDO: Repositorio oficial de Flutter para los .jar que faltan
        maven { url = uri("https://storage.googleapis.com/download.flutter.io") }
        
        // Tus espejos de Aliyun (útiles para dependencias de Android)
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/public") }

        // Repositorios estándar
        google()
        mavenCentral()
    }
}

include(":app")