# ProGuard rules for JetLagCrew Mobile
# Keep names for Flutter and some reflection-heavy libs
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.sentry.** { *; }
-keep class com.posthog.** { *; }
-keep class androidx.lifecycle.** { *; }
-keep class kotlinx.** { *; }

# Retrofit/OkHttp/Dio (on Android via plugins)
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn retrofit2.**

# Keep models used by gson/moshi if any (adjust as needed)
# -keep class com.jetlagcrew.mobile.** { *; }

# Optimize and obfuscate otherwise
-dontnote **

# Google Maps SDK for Android and Maps Utils
-keep class com.google.android.gms.maps.** { *; }
-keep interface com.google.android.gms.maps.** { *; }
-dontwarn com.google.android.gms.**

-keep class com.google.maps.android.** { *; }
-keep interface com.google.maps.android.** { *; }

# Flutter Google Maps plugin
-keep class io.flutter.plugins.googlemaps.** { *; }
