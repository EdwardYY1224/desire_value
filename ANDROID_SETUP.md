# Android Setup - Desire Value

Date: 2026-05-17

This machine now has a working Android SDK/JDK setup for Flutter debug builds.
Android Studio itself is still not installed, but command-line Android builds
can run.

## Current Status

- Android SDK: `D:\APP_DEV\Android\Sdk`
- JDK 17: `D:\APP_DEV\Android\jdk-17.0.12`
- Flutter Android SDK config: `D:\APP_DEV\Android\Sdk`
- Flutter JDK config: `D:\APP_DEV\Android\jdk-17.0.12`
- Android licenses: accepted.
- `flutter doctor -v`: Android toolchain passes.
- Debug APK output:
  `D:\APP_DEV\desire_value\build\app\outputs\flutter-apk\app-debug.apk`

## What Happened

Earlier checks showed Flutter could not locate Android SDK. Android Studio was
not installed, and two `winget` Android Studio install attempts timed out.

The machine did have an older SDK manager and OpenJDK under:

```text
C:\Program Files (x86)\Android\android-sdk
C:\Program Files (x86)\Android\openjdk\jdk-17.0.12
```

The old SDK path was not suitable for installing new packages because it lives
under `Program Files (x86)`. The JDK path also caused Flutter command issues
because of the parentheses in the path.

Resolution:

- Installed a writable SDK into `D:\APP_DEV\Android\Sdk`.
- Installed Android SDK Platform 36, build-tools 36.0.0, build-tools 28.0.3,
  platform-tools, and cmdline-tools.
- Copied JDK 17 to `D:\APP_DEV\Android\jdk-17.0.12`.
- Configured Flutter with:

```powershell
D:\APP_DEV\tools\flutter\bin\flutter.bat config --android-sdk "D:\APP_DEV\Android\Sdk"
D:\APP_DEV\tools\flutter\bin\flutter.bat config --jdk-dir "D:\APP_DEV\Android\jdk-17.0.12"
```

## Verification

Run:

```powershell
D:\APP_DEV\tools\flutter\bin\flutter.bat doctor -v
```

Expected Android section:

- Android SDK version 36.0.0
- Android SDK at `D:\APP_DEV\Android\Sdk`
- Java binary at `D:\APP_DEV\Android\jdk-17.0.12\bin\java`
- All Android licenses accepted

Debug APK build command:

```powershell
cd D:\APP_DEV\desire_value
D:\APP_DEV\tools\flutter\bin\flutter.bat build apk --debug
```

Latest debug APK:

- Path:
  `D:\APP_DEV\desire_value\build\app\outputs\flutter-apk\app-debug.apk`
- SHA256:
  `02EED4EDB0886ED1DB980E42014F49F2928FC93B7963B945B810F0F07960C5B1`

No Android device was connected during verification; `adb devices` returned an
empty device list.

## Device Smoke Test Checklist

After connecting an emulator or physical Android device, test:

- Calculator input and category selection.
- ETF preset selection and historical-return display.
- Cooldown decisions.
- History list, category filtering, and clear-history confirmation.
- Settings persistence after app restart.

## Still Required Before Store Release

- Final Android `applicationId` and Gradle namespace.
- Release signing configuration or Play App Signing setup.
- App icon and splash assets.
- Release build validation with `flutter build appbundle`.
- Device smoke test on at least one small and one large Android viewport.
