# ProGuard rules for Flutter release builds

# Keep Flutter classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep classes used by reflection
-keepclasseswithmembernames class * {
    @retrofit2.http.* <methods>;
}

# Keep generic signatures
-keepattributes Signature
-keepattributes Exceptions
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Keep JSR 305 annotations
-dontwarn javax.annotation.**

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep enum values
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Gson
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# Keep application classes that will be serialized/deserialized over Gson
-keep class com.tpex.healthcare.** { <fields>; }

# Dio
-dontwarn com.squareup.okhttp3.**
-dontwarn okhttp3.**
-dontwarn okio.**

# OneSignal
-keep class com.onesignal.** { *; }
-dontwarn com.onesignal.**

# Google Sign In
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Location services
-keep class com.google.android.gms.location.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.tasks.** { *; }

# File picker
-keep class androidx.lifecycle.** { *; }
-dontwarn androidx.lifecycle.**

# Cryptography
-keep class org.bouncycastle.** { *; }
-keep class com.android.org.conscrypt.** { *; }
-dontwarn org.bouncycastle.**
-dontwarn com.android.org.conscrypt.**

# Hive
-keep class com.tpex.healthcare.models.** { *; }
