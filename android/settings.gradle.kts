// Defensive code: Remove legacy ANDROID_PREFS_ROOT if ANDROID_USER_HOME is present
// to prevent Android Gradle Plugin from throwing AndroidLocationsException.
try {
    val processEnvironmentClass = Class.forName("java.lang.ProcessEnvironment")
    
    val theEnvironmentField = processEnvironmentClass.getDeclaredField("theEnvironment")
    theEnvironmentField.isAccessible = true
    val envMap = theEnvironmentField.get(null) as MutableMap<String, String>
    envMap.remove("ANDROID_PREFS_ROOT")

    val theCaseInsensitiveEnvironmentField = processEnvironmentClass.getDeclaredField("theCaseInsensitiveEnvironment")
    theCaseInsensitiveEnvironmentField.isAccessible = true
    val ciMap = theCaseInsensitiveEnvironmentField.get(null) as MutableMap<String, String>
    ciMap.remove("ANDROID_PREFS_ROOT")
} catch (e: Throwable) {
    // Fallback if not supported on current JVM version
}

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
    id("com.android.application") version "9.3.2" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
    // Firebase (Crashlytics, Analytics). Applied by :app only when google-services.json exists.
    id("com.google.gms.google-services") version "4.6.0" apply false
    id("com.google.firebase.crashlytics") version "3.0.8" apply false
}

include(":app")
