# Keep Google ML Kit Text Recognition (Latin + Chinese), Vision Common & Flutter plugin classes intact under R8
-keep class com.google.mlkit.** { *; }
-keep class com.google.mlkit.vision.text.chinese.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_common.** { *; }
-keep class com.google.android.libraries.vision.** { *; }
-keep class com.google_mlkit_text_recognition.** { *; }
-keep class com.google_mlkit_commons.** { *; }
-keep class io.flutter.plugins.imagepicker.** { *; }

# Optional ML Kit text recognition scripts not bundled.
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
