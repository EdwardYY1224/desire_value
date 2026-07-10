# Desire Value

A Flutter MVP for making rational spending decisions by turning today's purchase into potential future value.

## Current MVP

The current app includes:

- instant purchase name and price input
- `Why are you buying this?` purchase reason selector
- investment preset selection
- historical ETF mode and custom annual return mode
- 3M / 6M / 1Y / 3Y / 5Y / 10Y future value simulation
- monthly compound calculator using the selected ETF/custom return and horizon
- future value chart
- calm emotional messaging
- bilingual reflection copy
- 24-hour / 72-hour cooldown flow
- local history via `shared_preferences`
- History insight chart with Bought / Waiting / Skipped segments
- later update of Waiting decisions to Bought or Skipped

The app is not financial advice, not an investment recommendation engine, and not an anti-shopping app.

## Offline Market Data Package

The app uses an offline, bundled market-data profile package instead of calling market data APIs at runtime.

Current bundled ETF data is calibrated through:

```text
2026-07-09
```

Bundled asset:

```text
assets/data/preset_return_profiles.v1.json
```

Build/update command:

```powershell
python .\tool\build_preset_return_profiles.py --input-dir .\market_data --output .\assets\data\preset_return_profiles.v1.json
```

Source CSVs are local review artifacts and should use adjusted-close or total return series with columns:

```text
date, adjusted_close
```

Expected filenames:

```text
market_data\sp500.csv
market_data\nasdaq.csv
market_data\vt.csv
market_data\tw0050.csv
market_data\high_dividend.csv
market_data\bitcoin.csv
```

The app must remain fully usable when calibrated metrics are missing or an update fails.

## Run

Flutter SDK is installed locally at:

```text
D:\APP_DEV\tools\flutter
```

Use the local Flutter SDK directly:

```powershell
D:\APP_DEV\tools\flutter\bin\cache\dart-sdk\bin\dart.exe analyze lib test
D:\APP_DEV\tools\flutter\bin\cache\dart-sdk\bin\dart.exe run test
D:\APP_DEV\tools\flutter\bin\flutter.bat build web --no-wasm-dry-run
```

The current web preview build is served at:

```text
http://127.0.0.1:8087/
```

The current focus is the web/PWA build. Native `android/` and `ios/` project folders are not checked into the repo; regenerate them with `flutter create .` when a mobile build is needed (Android SDK/JDK required for APK, macOS/Xcode for iOS).

## Verification

Last verified:

- `dart.exe analyze lib test`
- focused pure Dart tests including calculator, return profiles, historical estimates, history insights, emotional messages, Naval reflections, and suggested purchase actions
- `flutter.bat test test\history_repository_test.dart --reporter expanded`
- `flutter.bat build web --no-wasm-dry-run`
- `flutter build apk --debug` was previously verified during Android setup
- `http://127.0.0.1:8087/` returned HTTP 200

## Google Play Handoff

Release handoff notes for the next agent are tracked in:

```text
D:\APP_DEV\GOOGLE_PLAY_HANDOFF.md
```

Important release blockers before Play upload:

- Android `applicationId` is still `com.example.desire_value`.
- Android release signing still uses debug signing.
- Store privacy policy, screenshots, and Play Data Safety answers are not finalized.

## Offline Market Data

FinLab is used only as an offline research/calibration tool, not as an app runtime dependency.

Fetch adjusted daily ETF and index data:

```powershell
python tool\fetch_finlab_daily_prices.py
```

Outputs are written to `market_data/finlab_daily/`, with preset-compatible single-symbol CSVs in `market_data/`. Rebuild the bundled calibration profile:

```powershell
python tool\build_preset_return_profiles.py
```
