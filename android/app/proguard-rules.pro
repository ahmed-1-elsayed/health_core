# Flutter local notifications receivers are referenced by name in the manifest.
-keep class com.dexterous.flutterlocalnotifications.** { *; }
# Firebase / Play services keep rules ship with their AARs; keep signatures for reflection.
-keepattributes Signature
-keepattributes *Annotation*
