import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
val hasReleaseKeystore =
    keystorePropertiesFile.exists() &&
        !keystoreProperties.getProperty("storeFile").isNullOrBlank()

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

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Uses android/key.properties when present; falls back to debug key for local dev builds.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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

dependencies {
    // Bundles Chinese + Latin on-device OCR together for English, Malay, and Chinese receipts.
    implementation("com.google.mlkit:text-recognition-chinese:16.0.1")
}

// Automatically export human-friendly named APKs (both universal and --split-per-abi)
// alongside Flutter's default outputs without breaking Flutter CLI lookup.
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
        val srcVariantDir = if (isDebugTask) "debug" else "release"
        val abiSuffixes = listOf("", "arm64-v8a", "armeabi-v7a", "x86_64")

        doLast {
            val flutterApkDir = rootProject.layout.buildDirectory.dir("../build/app/outputs/flutter-apk").get().asFile
            flutterApkDir.mkdirs()

            for (abi in abiSuffixes) {
                val srcApkName = if (abi.isEmpty()) {
                    "app-$srcVariantDir.apk"
                } else {
                    "app-$abi-$srcVariantDir.apk"
                }
                val targetFileName = if (abi.isEmpty()) {
                    "personal_finance_tracking_${channel}_v${apkVersion}.apk"
                } else {
                    "personal_finance_tracking_${channel}_v${apkVersion}-${abi}.apk"
                }
                val freshApk = layout.buildDirectory.file("outputs/apk/$srcVariantDir/$srcApkName").get().asFile

                if (freshApk.exists()) {
                    val destFile = File(flutterApkDir, targetFileName)
                    freshApk.copyTo(destFile, overwrite = true)
                    println("Exported named APK: ${destFile.absolutePath}")
                }
            }
        }
    }
}
