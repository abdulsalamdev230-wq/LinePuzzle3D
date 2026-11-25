# Android build and release guide

The project ships with two export presets in `export_presets.cfg`:

| Preset | Output | Use |
| --- | --- | --- |
| `Android Debug` | `build/LinePuzzle3D-debug.apk` | Device testing, sideloading |
| `Android Play (AAB)` | `build/LinePuzzle3D-release.aab` | Google Play upload |

The package id is **`com.salam.linedrawpuzzle3d`** in both presets. It must be
unique on Play and can never be changed after publishing — change it in both
presets (`package/unique_name`) only if you have not uploaded yet.

## 1. Toolchain

You need:

- **Godot 4.7.2** editor (the version this project was built with).
- **Godot export templates 4.7.2** (the `.tpz` from the Godot download page).
- **JDK 17** (Android Gradle Plugin requires 17; JDK 8/21 may fail).
- **Android SDK** with Platform 35, Build-Tools 35+, Platform-Tools.
- **Android build template** in the project (only needed for AAB / Gradle).

### Install export templates

1. Download `Godot_v4.7.2-stable_export_templates.tpz`.
2. Extract it. It contains a `templates/` folder.
3. Copy the **contents** of `templates/` into:
   - Windows: `%APPDATA%\Godot\export_templates\4.7.2.stable\`
   - macOS: `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`
   - Linux: `~/.local/share/godot/export_templates/4.7.2.stable/`

The folder must contain `android_debug.apk`, `android_release.apk` and
`android_source.zip` (among the other platform templates).

### Install JDK 17 and the SDK

1. Install a JDK 17 (Eclipse Temurin, Microsoft OpenJDK, Zulu…).
2. In Godot: **Editor → Editor Settings → Export → Android**
   - **Java SDK Path** → the JDK 17 folder.
   - **Android SDK Path** → the SDK folder (contains `platform-tools/`).
3. In the SDK Manager install **Android SDK Platform 35**, **Build-Tools 35.x**
   and **Platform-Tools**.

### Debug keystore

Godot needs a debug keystore to sign debug APKs. Create the standard Android
debug key (not secret, not for Play):

```bash
keytool -genkeypair -v \
  -keystore "$HOME/.android/debug.keystore" \
  -storepass android -keypass android \
  -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Android Debug,O=Android,C=US"
```

Set it in **Editor Settings → Export → Android → Debug Keystore**, with user
`androiddebugkey` and password `android`. Alternatively fill `keystore/debug*`
in the debug preset. Do not commit this keystore.

## 2. Build the debug APK

> **Verified in this environment:** the debug APK built successfully with
> Godot 4.7.2, JDK 17.0.21.1 and Build-Tools 36.0.0. Output was 58 MB, package
> `com.salam.linedrawpuzzle3d`, `minSdkVersion 24`, `targetSdkVersion 36`,
> signed with the debug keystore (`CN=Android Debug`) and confirmed with
> `aapt2` / `apksigner`. The Gradle-based AAB template is already installed in
> `android/` and requires an internet connection the first time to fetch
> Gradle 8.11.1 and the Android Gradle Plugin 8.6.1.

From the project folder:

```bash
mkdir -p build
godot --headless --path . --export-debug "Android Debug" build/LinePuzzle3D-debug.apk
```

If the preset name does not resolve, open the project once in the editor and use
**Project → Export → Android Debug → Export Project**.

Install on a connected device:

```bash
adb install -r build/LinePuzzle3D-debug.apk
adb shell am start -n com.salam.linedrawpuzzle3d/com.godot.game.GodotApp
```

## 3. Create a release keystore (once)

Keep it **outside the repository** and back it up securely. Losing it means you
cannot update the app on Play.

```bash
keytool -genkeypair -v \
  -keystore ~/keys/linepuzzle3d-release.keystore \
  -alias linepuzzle3d \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=Your Name, OU=Games, O=Your Studio, L=City, S=State, C=US"
```

Store passwords in a password manager or CI secret store. **Never** commit the
keystore, `keystore.properties`, or passwords.

## 4. Build the Play AAB

AAB requires the Gradle build path, which requires the Android build template:

1. Install it: **Project → Install Android Build Template…** (or
   `godot --headless --path . --install-android-build-template`).
2. Open **Project → Export → Android Play (AAB)**.
3. Under **Keystore**, set:
   - **Release Keystore** → your `.keystore`
   - **Release User** → your alias
   - **Release Password** → your password
4. Ensure **Gradle Build → Use Gradle Build** is on and **Export Format** is
   **Android App Bundle**.
5. Export, or run:

```bash
godot --headless --path . --export-release "Android Play (AAB)" build/LinePuzzle3D-release.aab
```

6. Verify the bundle:

```bash
bundletool build-apks --bundle=build/LinePuzzle3D-release.aab \
  --output=build/LinePuzzle3D.apks --mode=universal
bundletool install-apks --apks=build/LinePuzzle3D.apks
```

> The committed preset leaves the release keystore fields empty on purpose.
> Supply them at export time; never save a production password into a file that
> is committed.

## 5. Versioning

Both presets currently use:

```
version/code=1
version/name="1.0.0"
```

For every Play upload, increment `version/code` (integer, must be higher than the
previous upload) and set `version/name` to the player-facing version. Keep them
in sync in both presets.

## 6. Google Play checklist

- [x] Package id: `com.salam.linedrawpuzzle3d` (change before first upload only).
- [x] App name: **Line Draw Puzzle 3D**.
- [ ] Adaptive icon: foreground/background set (48–432 px variants generated in
      `assets/icons/`).
- [ ] Portrait-only (`project.godot` → display/window/handheld/orientation).
- [ ] Permissions: only `VIBRATE` is requested. No internet, storage, location,
      ads or analytics permissions.
- [ ] Data safety form: the game collects **no** personal data and has no
      network code; progress stays in app-private storage.
- [ ] Content rating: everyone / no user-generated content.
- [ ] Privacy policy URL: not required for a no-data game in most regions, but
      confirm current Play policy for your account.
- [ ] Upload the signed `.aab` to an internal testing track first.
- [ ] Testers install from the track on at least one low-end and one high-end
      device; check frame rate, safe areas, back button and audio focus.
- [ ] Store listing: screenshots (portrait), feature graphic, short/full
      description, app icon 512×512.
- [ ] Target API level: 35 (set in the presets).

## 7. Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| `Android export templates not found` | Templates are in the wrong folder; they must be directly under `export_templates/4.7.2.stable/`, not nested again. |
| `Debug keystore not configured` | Create the debug keystore and set it in Editor Settings or the preset. |
| `Unsupported Java version` / Gradle fails | Use JDK 17 and point `JAVA_HOME` and Godot's Java SDK path at it. |
| `Android SDK path is invalid` | Point at the SDK root containing `platform-tools/`, and install Platform 35 + Build-Tools. |
| AAB export asks for a release key | Set the release keystore fields in the AAB preset or export dialog. |
| App installs but shows a black screen | Check `adb logcat`; the Compatibility renderer needs GLES 2.0/3.0. All target devices support it. |
| Save resets after update | Ensure the package id stays identical; saves live under that package's private directory. |

## 8. What is intentionally not included

- No production signing key, password or Play credentials.
- No `google-services.json`, ads SDK or analytics SDK.
- No published listing; publishing is the account owner's action.
