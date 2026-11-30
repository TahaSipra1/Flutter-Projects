# Keep Flutter dotenv, Dio, and model/serialization classes intact if R8 minification is enabled
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}
-dontwarn okhttp3.**
-dontwarn okio.**
