# NutriMind AI — Final Release Check (2026-12-28)

Version: 1.0.0+1 · Package: com.example.health_care_app · Flutter 3.50.4

## Verdict
App code is release-quality; the bundle is NOT uploadable to Google Play yet
because of signing + applicationId (below). Everything else passes.

## Passed
- Code: dart format clean (61 files), flutter analyze: no issues.
- Tests: 31/31 unit/widget tests pass (plan math, meal serialization,
  tracking, chat, startup ordering regression, dialogs).
- Emulator smoke (debug + release APK): Home/Chat/History/Settings render,
  Arabic RTL + English, weight log, chat scope guard, no Flutter exceptions
  in logcat.
- Performance/size: R8 minify + resource shrinking enabled, icon fonts
  tree-shaken 99.5%+, unused http dependency removed.
  - app-arm64-v8a-release.apk: 21.36 MB (most phones)
  - app-armeabi-v7a-release.apk: 19.53 MB
  - app-x86_64-release.apk: 22.66 MB (emulator)
  - app-release.aab: 58.51 MB (Play delivers ~21 MB per device)
- Security: allowBackup=false, usesCleartextTraffic=false, legacy storage
  permission capped at Android 12, per-user local data in secure storage,
  chat restricted to nutrition/health/app scope, no hardcoded API secrets
  in lib (Firebase config is identifiers, protected by App Check + rules),
  App Check Play Integrity in release / debug provider in debug.
- Permissions in merged manifest: INTERNET, CAMERA, READ_MEDIA_IMAGES,
  POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED (+ library ACCESS_NETWORK_STATE,
  VIBRATE). All justified by features; declare them in Play Data Safety.

## Blockers before Google Play upload
1. Signing: release currently uses DEBUG keys. Create an upload keystore,
   add android/key.properties (never commit it), wire signingConfigs.release.
   Play rejects debug-signed bundles.
2. applicationId is com.example.health_care_app. Play blocks com.example.*
   and it can never change after first upload. Pick a real ID
   (e.g. com.elgohary.nutrimind), register it in Firebase (new Android app +
   google-services.json), add its SHA-1/SHA-256 for App Check Play Integrity.
3. App Check: register release SHA fingerprints; debug token does not work
   for release users.
4. Play Console: privacy policy URL (app collects account email, meal photos
   sent to Gemini, health data), Data Safety form, content rating, target
   audience, screenshots, 12 testers/14 days closed test for new personal
   accounts.
5. Real-phone test: reminder notification firing, camera/gallery, chat +
   meal photo on release build (Play Integrity), Arabic layout visual check.

## Known limits (accepted)
- Chat history is in-memory only (not saved per user); meals/plan/weight/
  water are saved per user locally. No Firestore sync yet.
- 19 packages have newer major versions (firebase_ai 5.x, firebase_core 5.x,
  google_fonts 9, secure_storage 11): upgrade after release, not before.
- AGP/Kotlin version warnings from Flutter: upgrade toolchain after release.
- Repo has many uncommitted changes: commit before publishing.

## Artifacts
- build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (share/test)
- build/app/outputs/bundle/release/app-release.aab (Play upload, after signing fix)
