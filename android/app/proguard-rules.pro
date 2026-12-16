############################################
# Flutter base
############################################
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.**

############################################
# AndroidX
############################################
-keep class androidx.** { *; }
-dontwarn androidx.**

############################################
# Kotlin
############################################
-keep class kotlin.Metadata { *; }

############################################
# TensorFlow Lite (CORE + GPU)
############################################
-keep class org.tensorflow.** { *; }
-keepclassmembers class org.tensorflow.** { *; }
-dontwarn org.tensorflow.**

-keep class org.tensorflow.lite.gpu.** { *; }
-keepclassmembers class org.tensorflow.lite.gpu.** { *; }

-keep class org.tensorflow.lite.gpu.GpuDelegateFactory$Options { *; }
-keep class org.tensorflow.lite.gpu.GpuDelegateFactory$Options$GpuBackend { *; }

############################################
# TFLite Flutter Plugin
############################################
-keep class com.tflite_flutter.** { *; }
-dontwarn com.tflite_flutter.**

############################################
# Image Cropper (uCrop)
############################################
-keep class com.yalantis.ucrop.** { *; }
-keepclassmembers class com.yalantis.ucrop.** { *; }

############################################
# OkHttp (used by uCrop, PDF, printing)
############################################
-keep class okhttp3.** { *; }
-keepclassmembers class okhttp3.** { *; }
-dontwarn okhttp3.**

############################################
# PDF & Printing
############################################
-keep class com.shockwave.** { *; }
-keep class net.nfet.flutter.printing.** { *; }
-dontwarn com.shockwave.**
-dontwarn net.nfet.flutter.printing.**

############################################
# Razorpay
############################################
-keepattributes *Annotation*
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**

############################################
# Facebook SDK
############################################
-keep class com.facebook.** { *; }
-dontwarn com.facebook.**

############################################
# Google Play Services + Firebase
############################################
-keep class com.google.android.gms.** { *; }
-keep class com.google.firebase.** { *; }
-dontwarn com.google.android.gms.**
-dontwarn com.google.firebase.**

############################################
# WebView
############################################
-keep class android.webkit.** { *; }

############################################
# File Picker / Open File
############################################
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-keep class com.crazecoder.openfile.** { *; }

############################################
# JSON / Gson (Flutter APIs)
############################################
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

############################################
# Prevent native method stripping
############################################
-keepclasseswithmembernames class * {
    native <methods>;
}
