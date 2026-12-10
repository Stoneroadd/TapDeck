# The panel calls these methods by their JavaScript names through WebView's bridge.
-keepattributes JavascriptInterface
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
