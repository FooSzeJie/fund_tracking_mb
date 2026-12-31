plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.personal_finance_tracking_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.personal_finance_tracking_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(flutter.minSdkVersion, 21)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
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

// Automatically export a human-friendly named APK alongside Flutter's default
// app-debug.apk / app-release.apk without breaking Flutter CLI output lookup.
// Override anytime with: -PapkChannel=beta -PapkVersion=0.0.1
tasks.configureEach {
    if (name == "assembleDebug" || name == "assembleRelease") {
        val isDebugTask = name == "assembleDebug"
        val channel = (project.findProperty("apkChannel") as String?)?.trim()
            ?.takeIf { it.isNotEmpty() }
            ?: if (isDebugTask) "beta" else "release"
        val apkVersion = (project.findProperty("apkVersion") as String?)?.trim()
            ?.takeIf { it.isNotEmpty() }
            ?: (android.defaultConfig.versionName ?: "1.0.0")
        val srcApkName = if (isDebugTask) "app-debug.apk" else "app-release.apk"
        val srcVariantDir = if (isDebugTask) "debug" else "release"
        val targetFileName = "personal_finance_tracking_${channel}_v${apkVersion}.apk"

        doLast {
            val flutterApkDir = rootProject.layout.buildDirectory.dir("../build/app/outputs/flutter-apk").get().asFile
            val freshApk = layout.buildDirectory.file("outputs/apk/$srcVariantDir/$srcApkName").get().asFile
            val fallbackApk = File(flutterApkDir, srcApkName)
            val sourceFile = if (freshApk.exists()) freshApk else fallbackApk

            if (sourceFile.exists()) {
                flutterApkDir.mkdirs()
                val destFile = File(flutterApkDir, targetFileName)
                sourceFile.copyTo(destFile, overwrite = true)
                println("Exported named APK: ${destFile.absolutePath}")
            }
        }
    }
}
