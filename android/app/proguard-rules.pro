# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Missing classes from Flutter deferred components (Play Store SplitCompat)
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# Play Billing Library
-keep class com.android.vending.billing.** { *; }
-keep class com.google.android.gms.internal.play_billing.** { *; }
-keep class com.google.android.gms.common.internal.ReflectedParcelable { *; }
-keep class com.google.android.gms.common.internal.safeparcel.SafeParcelable { *; }

# Drift / SQLite
-keep class net.sqlcipher.** { *; }
-keep class org.sqlite.** { *; }

# JSON Serialization (keep models if they are used for JSON)
-keepclassmembers class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
-keep class thajcina.data.database.** { *; }
