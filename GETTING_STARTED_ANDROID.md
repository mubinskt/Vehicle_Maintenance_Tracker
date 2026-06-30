# Vehicle Maintenance Tracker - Beginner Android Run Guide

This guide is for first-time Flutter users on Linux.

## 1) One-time setup check

From the project root, run:

- `flutter doctor -v`

If Android shows issues, fix them in this order:

1. Open Android Studio.
2. Go to **More Actions > SDK Manager**.
3. In **SDK Tools**, install:
   - **Android SDK Command-line Tools (latest)**
   - **Android SDK Platform-Tools**
   - **Android SDK Build-Tools**
4. Click **Apply**.
5. Back in terminal, run:
   - `flutter doctor --android-licenses`
   - Accept all licenses.
6. Re-run:
   - `flutter doctor -v`

You are ready when Android toolchain has a green check.

## 2) Open and run in Android Studio (easy way)

1. Open Android Studio.
2. Click **Open** and choose this folder:
   - `/home/ms70874/Documents/Github/androidTestApp`
3. Wait for Gradle/Flutter indexing to finish.
4. Create an emulator:
   - **Tools > Device Manager > Create device**
   - Pick a phone and download a system image (recommended: API 35+).
5. Start the emulator.
6. At the top bar, select device + `main.dart`.
7. Click the green **Run** button.

## 3) Run from terminal (recommended for learning)

From project root:

1. Get packages:
   - `flutter pub get`
2. List devices:
   - `flutter devices`
3. Run debug app on Android emulator:
   - `flutter run -d <device_id>`

Example:
- `flutter run -d emulator-5554`

Useful during run:
- `r` = hot reload
- `R` = hot restart
- `q` = quit

## 4) Build installable Android APK

- Debug APK:
  - `flutter build apk --debug`
- Release APK:
  - `flutter build apk --release`

Output path:
- `build/app/outputs/flutter-apk/app-release.apk`

## 5) Common beginner issues

### A) "core library desugaring" error
Already fixed in this project by enabling desugaring in Android Gradle config.

### B) No Android device found
- Start emulator in Device Manager, or
- Connect real phone with USB debugging enabled.

### C) Licenses not accepted
Run:
- `flutter doctor --android-licenses`

### D) Gradle build slow first time
Normal. First build downloads Android dependencies.

### E) Web error: "When compiling to the web, the `web` parameter needs to be set"
This app uses Drift (SQLite). Web requires extra Drift web setup files.

Fastest workaround:
- Run on Linux desktop: `flutter run -d linux`
- Or run on real Android phone: `flutter run -d <phone_id>`

If you still want web later, configure Drift web assets (`sqlite3.wasm`, `drift_worker.js`) and pass `web:` options in the database connection.

## 6) What to do next in this project

Current app has:
- project architecture + routing + theme
- Drift database schema
- vehicle model/repository base
- dashboard screen

Next feature slice should be **Vehicle List + Add/Edit/Delete/Search**.
