# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**    { *; }
-keep class io.flutter.view.**    { *; }
-keep class io.flutter.**         { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Play Core (Flutter uses this for deferred components)
-dontwarn com.google.android.play.core.**

# Keep annotation attributes
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses,EnclosingMethod

# Play services tasks
-keep class com.google.android.gms.tasks.** { *; }

# Firebase Messaging
-keep class com.google.firebase.messaging.** { *; }

# Flutter local notifications
-keep class com.dexterous.** { *; }

# AndroidX
-keep class androidx.** { *; }
-dontwarn androidx.**
