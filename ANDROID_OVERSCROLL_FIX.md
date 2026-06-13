Why this is needed

Android's native WebView can show a rubber-band/edge-effect bounce that CSS alone doesn't always prevent. The web workaround in `www/index.html` helps, but the most reliable fix is to set the native WebView's overscroll mode to `OVER_SCROLL_NEVER` in your Android `MainActivity`.

What I added

- A JS workaround is already added to `www/index.html` to prevent most bounce in Android WebView.
- This repo now includes `scripts/patch_android_overscroll.sh` — a safe helper to patch `MainActivity.java` or `MainActivity.kt` when an Android project exists.

How to apply the native fix locally

1. Add Android platform (if using Capacitor):

```bash
npx cap add android
npx cap sync android
```

2. Run the helper script from the repository root to patch `MainActivity` automatically:

```bash
bash scripts/patch_android_overscroll.sh
```

3. Open Android Studio and build/run the app:

```bash
npx cap open android
# then build/run from Android Studio
```

CI (GitHub Actions) hint

If you build the Android app in CI after generating the Android platform, run the patch script as a step before building the APK/Bundle.

Caveats

- The script attempts to update typical `MainActivity` files. Review the patched files in your Android project and adjust manually if your project structure differs.
- If you control the Android project directly, the most precise edit is to add this inside `onCreate` after `super.onCreate(...)`:

Java:
```java
try {
  this.getBridge().getWebView().getView().setOverScrollMode(android.view.View.OVER_SCROLL_NEVER);
} catch (Throwable _e) {}
```

Kotlin:
```kotlin
try {
  bridge.webView?.view?.overScrollMode = android.view.View.OVER_SCROLL_NEVER
} catch (e: Throwable) {}
```
