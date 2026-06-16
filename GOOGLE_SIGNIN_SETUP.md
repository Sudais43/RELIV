# Google Sign-In Setup for Reliv (Android APK demos)

Google Sign-In fails on a new machine or after switching branches when the **debug keystore SHA-1** is not registered in Firebase. Each developer machine has its own debug keystore unless you share one.

## Quick fix (each developer, once per machine)

1. Get your debug SHA-1:

```bash
cd android
./gradlew signingReport
```

On Windows (PowerShell):

```powershell
cd android
.\gradlew signingReport
```

Copy the **SHA-1** under `Variant: debug` for `com.example.reliv`.

2. Open Firebase Console → Project settings → Your apps → Android app (`com.example.reliv`).

3. Click **Add fingerprint** and paste the SHA-1.

4. Download the updated `google-services.json` and replace `android/app/google-services.json`.

5. Rebuild the APK:

```bash
flutter clean
flutter pub get
flutter build apk --debug
```

## Why branch switches break Sign-In

- `google-services.json` may change between branches (different SHA-1 entries).
- A colleague's machine SHA-1 may not be in Firebase yet.
- The app initializes Google Sign-In with the **Web client ID** (`serverClientId`) required for Firebase Auth ID tokens on Android.

## Release APK demos

For release builds, add the **release keystore SHA-1** the same way. Use a shared release keystore for team demos so only one fingerprint is needed.

## Package name

Must stay **`com.example.reliv`** — it must match Firebase and `android/app/build.gradle.kts`.
