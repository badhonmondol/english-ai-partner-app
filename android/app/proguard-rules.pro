# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep MainActivity
-keep class com.englishpartner.app.MainActivity { *; }

# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }

# Kotlin coroutines
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}