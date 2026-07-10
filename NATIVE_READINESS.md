# Native Readiness - Desire Value

Date: 2026-05-16

This document records the current Android/iOS readiness state for the Desire
Value Flutter MVP. It is a release-preparation checklist, not a store-release
approval.

## Current Status

- Flutter project folders for Android and iOS are present.
- App display name is set to `Desire Value` on Android and iOS.
- App version is currently `1.0.0+1` from `pubspec.yaml`.
- Runtime market data is bundled offline in
  `assets/data/preset_return_profiles.v1.json`; FinLab is not an app runtime
  dependency.
- The app currently uses local `shared_preferences` storage only.

## Android

Inspected:

- `android/app/src/main/AndroidManifest.xml`
- `android/app/build.gradle.kts`
- `android/app/src/main/res/`

Findings:

- Display name: `Desire Value`.
- Permissions: no explicit app permissions are requested.
- Package visibility query: Flutter template `PROCESS_TEXT` query is present.
- Launcher icons are still the default Flutter generated icons.
- `applicationId` and `namespace` are still `com.example.desire_value`.
- Release signing still uses the debug signing config.

Release blockers:

- Choose a final unique Android package id before Play release.
- Configure real release signing / Play App Signing.
- Replace default launcher icon and review launch background/splash assets.
- Run an Android device or emulator smoke test.
- Run a release app bundle build before Play release.

Setup notes:

- See `ANDROID_SETUP.md` for the current machine check and install steps.

## iOS

Inspected:

- `ios/Runner/Info.plist`
- `ios/Runner.xcodeproj/project.pbxproj`
- `ios/Runner/Assets.xcassets/`

Findings:

- Display name: `Desire Value`.
- Bundle identifier is still the template-like `com.example.desireValue`.
- No iOS permission usage strings are currently required by app features.
- App icons and launch images are still template generated assets.
- Supported orientations include portrait and landscape on iPhone, and all
  listed orientations on iPad.

Release blockers:

- Use macOS/Xcode for iOS build validation.
- Choose a final Bundle ID and Apple Team signing setup.
- Replace default AppIcon and launch assets.
- Decide whether the phone app should remain landscape-capable or be portrait
  first.
- Run TestFlight/device smoke testing before App Store submission.

## Store Privacy And Data Safety

Current app behavior:

- No login.
- No backend sync.
- No push notifications.
- No analytics/crash SDK is currently configured.
- Local purchase-consideration history is stored on device only.
- Financial ETF/profile data is bundled as static offline data.

Before release:

- Verify App Store privacy labels and Google Play Data Safety against the final
  SDK list.
- Re-check privacy statements if analytics, crash reporting, backend sync, or
  account features are added.

## Validation Notes

Use these commands for the current Windows environment:

```powershell
D:\APP_DEV\tools\flutter\bin\cache\dart-sdk\bin\dart.exe analyze lib test
D:\APP_DEV\tools\flutter\bin\cache\dart-sdk\bin\dart.exe run test --reporter expanded --concurrency 1 test\app_settings_test.dart test\return_profile_test.dart test\history_insights_test.dart test\future_value_calculator_test.dart test\emotional_message_service_test.dart
D:\APP_DEV\tools\flutter\bin\flutter.bat test test\history_repository_test.dart --reporter expanded
D:\APP_DEV\tools\flutter\bin\flutter.bat build web --no-wasm-dry-run
D:\APP_DEV\tools\flutter\bin\flutter.bat doctor -v
```

Known local limitation:

- Headless Playwright can load the web preview assets, but currently renders a
  blank Flutter shell in this environment. Mobile viewport visual verification
  still needs manual in-app browser, emulator, simulator, or device checking.

Latest validation on 2026-05-17:

- `dart.exe analyze lib test` passed.
- Raw Dart unit tests passed for settings, return profiles, history insights,
  future-value calculation, and emotional messages.
- `flutter.bat test test\history_repository_test.dart --reporter expanded`
  passed.
- `python -m json.tool` validated `preset_return_profiles.v1.json` and the
  FinLab daily-data manifest.
- `python -m py_compile` passed for the profile builder and FinLab fetcher
  tools.
- `flutter.bat build web --no-wasm-dry-run` passed.
- `http://127.0.0.1:8087/` returned HTTP 200.
- Android SDK was installed to `D:\APP_DEV\Android\Sdk`.
- Flutter was configured with Android SDK
  `D:\APP_DEV\Android\Sdk` and JDK `D:\APP_DEV\Android\jdk-17.0.12`.
- `flutter.bat doctor -v` now reports the Android toolchain passing with
  Android SDK version 36.0.0 and all Android licenses accepted.
- `flutter.bat build apk --debug` produced
  `build\app\outputs\flutter-apk\app-debug.apk`.
- APK SHA256:
  `02EED4EDB0886ED1DB980E42014F49F2928FC93B7963B945B810F0F07960C5B1`.
- `adb devices` returned an empty device list, so Android device/emulator smoke
  testing is still pending.
