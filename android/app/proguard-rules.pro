# Flutter and the plugins ship their own consumer rules; these keep the classes
# the ads and billing SDKs load reflectively.
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }
-keep class com.revenuecat.purchases.** { *; }
-dontwarn com.google.android.gms.ads.**
