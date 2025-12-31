############################################
# Flutter base (safe defaults)
############################################
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.**

############################################
# AndroidX / Annotations
############################################
-keep class androidx.annotation.** { *; }
-dontwarn androidx.**

############################################
# TensorFlow Lite core + GPU delegate
############################################
-keep class org.tensorflow.** { *; }
-keepclassmembers class org.tensorflow.** { *; }

-keep class org.tensorflow.lite.gpu.** { *; }
-keepclassmembers class org.tensorflow.lite.gpu.** { *; }

# Prevent R8 from stripping nested options
-keep class org.tensorflow.lite.gpu.GpuDelegateFactory$Options { *; }
-keep class org.tensorflow.lite.gpu.GpuDelegateFactory$Options$GpuBackend { *; }

############################################
# UCrop (image cropper)
############################################
-keep class com.yalantis.ucrop.** { *; }
-keepclassmembers class com.yalantis.ucrop.** { *; }

############################################
# OkHttp (used internally by UCrop)
############################################
-keep class okhttp3.** { *; }
-keepclassmembers class okhttp3.** { *; }
-dontwarn okhttp3.**

############################################
# Razorpay SDK
############################################
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**

############################################
# Firebase & Google Play Services
############################################
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

############################################
# Facebook SDK
############################################
-keep class com.facebook.** { *; }
-dontwarn com.facebook.**

############################################
# Kotlin metadata (prevents crashes)
############################################
-keep class kotlin.Metadata { *; }

############################################
# Prevent R8 from stripping native methods
############################################
-keepclasseswithmembernames class * {
    native <methods>;
}

############################################
# Keep all models used via reflection (Flutter JSON, APIs)
############################################
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
