# Flutter and the plugins ship their own consumer rules; these keep the classes
# the ads and billing SDKs load reflectively.
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }
-keep class com.revenuecat.purchases.** { *; }
-dontwarn com.google.android.gms.ads.**

# androidx.work instantiates this class by name; shrinking it away kills the app
# inside InitializationProvider before any Dart runs.
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
