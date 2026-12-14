# Shake Light

Shake the phone hard 3 times (within about 1.5 s) and the flashlight toggles; the same gesture turns it off. Runs in the background and with
the screen off through a foreground service (persistent notification with **Toggle light** and
**Stop** buttons). Gives a short buzz when a shake registers.

- Native Kotlin, framework APIs only (no AndroidX, no third-party libraries).
- No INTERNET permission, no analytics, no ads. Torch via `CameraManager.setTorchMode` (no camera permission needed).
- minSdk 26 (Android 8), targetSdk 36 (Android 16, Google Play's minimum for new apps since Aug 31, 2026). Sensitivity: Gentle 2.6g / Normal 3.2g / Firm 3.8g per shake, 3 shakes inside 1.5 s (shakes at least 0.25 s apart), 1.5 s cooldown. Tune in `ShakeDetector.kt` (companion constants) and `Prefs.kt`.
- Sideload builds (`build-on-mac.sh`) use the debug key. Play builds (`build-play-bundle.sh`) use your upload key from `keystore.properties`; with no such file, release falls back to the debug key.

## Build (Mac, one command)

```
./build-on-mac.sh
```

Output: `ShakeLight.apk` in this folder. Needs Homebrew; the script adds JDK 17 and the Android SDK if missing.
Alternative: open the folder in Android Studio, then Build > Build App Bundle(s) / APK(s) > Build APK(s).

## Play Store bundle (Mac)

```
./make-upload-key.sh      # once: creates upload-key.jks + keystore.properties (gitignored). Back both up offline.
./build-play-bundle.sh    # builds ShakeLight.aab, refuses to finish if it is debug-signed
```

Upload `ShakeLight.aab` in Play Console under Testing > Internal testing. Never commit the keystore or its password.

## Install on the Galaxy

1. Get `ShakeLight.apk` onto the phone (USB, Quick Share, Google Drive, or email to yourself).
2. Open it from **My Files** (or the app you used to open it).
3. When asked, tap **Settings** and turn on **Allow from this source** for that app, then go back and tap **Install**.
4. If Play Protect warns about an unknown developer, tap **More details > Install anyway**.
5. Open Shake Light, allow notifications, tap **Start shake detection**, then shake hard 3 times.
6. For reliable screen-off use: Settings > Apps > Shake Light > Battery > **Unrestricted**.

## Files

- `app/src/main/java/com/hueandlogic/shakelight/ShakeDetector.kt` — shake math
- `Torch.kt` — flashlight on/off, stays in sync with the quick-settings tile
- `ShakeService.kt` — foreground service, wake lock, notification
- `MainActivity.kt` — start/stop, test button, sensitivity, battery settings shortcut

## Undo

Long-press the app icon > Uninstall. Nothing else is changed on the phone.
