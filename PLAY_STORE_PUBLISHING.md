# Google Play publishing checklist

## Before building

- Create a Google Play developer account and a new app in Play Console using `com.scroll.azkaar`; the application ID cannot be changed after publishing.
- Create an upload keystore and keep a secure, backed-up copy of it and its passwords. Do not commit the keystore or `android/key.properties`.
- Copy `android/key.properties.template` to `android/key.properties` and set `storePassword`, `keyPassword`, `keyAlias`, and `storeFile`. `storeFile` is resolved relative to the Android project root, so a path such as `upload-keystore.jks` should point to a file under `android/`.
- Update the installed Flutter/Android toolchain to support API 36. This project currently inherits its compile and target SDK versions from Flutter 3.32.8, which uses API 35. Google Play requires new apps and updates for standard Android apps to target Android 16 (API 36) as of August 31, 2026. Install the API 36 Android SDK platform/build tools and use compatible Flutter and Android Gradle Plugin versions.
- Set a new version and monotonically increasing build number in `pubspec.yaml` for the first upload and every subsequent Play release (currently `1.6.1+7`).
- Prepare the Play listing: app name, short/full descriptions, screenshots, 512×512 store icon, feature graphic, category, contact details, and a public privacy-policy URL. Complete Data safety, content rating, target audience, ads, and app-access declarations accurately in Play Console.

## Build and test

From the project root, run `flutter pub get`, `flutter analyze`, and `flutter test`. Resolve any failures before release. Build the Play Store Android App Bundle with `flutter build appbundle --release`; the bundle is created at `build/app/outputs/bundle/release/app-release.aab`.

The release build now requires the configured upload key rather than falling back to the debug key. Upload the `.aab` to an internal testing track first, install it through Play testing, and verify the full release build on supported devices before promoting it to production. Play App Signing will manage the app-signing key; the locally configured key is the upload key.

## Submit

In Play Console, create a release on the internal testing track, upload the AAB, review Play's bundle/device compatibility and policy checks, add testers, and roll out to internal testing. Complete any required account testing steps shown in Console (new personal developer accounts can have a mandatory closed-testing period). After testing, create the production release, complete all outstanding dashboard declarations, and submit it for review.

Google's current target API policy: https://support.google.com/googleplay/android-developer/answer/11926878