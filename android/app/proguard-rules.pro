# Flutter's own keep rules are injected by the Flutter Gradle plugin; only
# app-specific additions belong here.

# Flutter references Play Core deferred-component classes that this app does
# not ship; silence the R8 missing-class errors.
-dontwarn com.google.android.play.core.**
