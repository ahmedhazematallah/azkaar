# Google Play publishing checklist

## Before building

- Create a Google Play developer account and a new app in Play Console using `com.scroll.azkaar`; the application ID cannot be changed after publishing.
- Create an upload keystore and keep a secure, backed-up copy of it and its passwords. Do not commit the keystore or `android/key.properties`.
- Keep your keystore outside the repository. Use `android/key.properties.template` as a guide for `~/android-keys/azkaar/key.properties`. Set `storeFile` to the absolute path of your keystore and fill in the alias and passwords. Restrict the directory to mode 700 and both files to 600. Gradle falls back to `android/key.properties` if the external file is absent. Relative keystore paths resolve from `android/`.
- Install Android SDK Platform 36 and Build Tools 35.0.0. The app compiles against and targets API 36 with a minimum SDK of 24. Use JDK 17 with the project Gradle wrapper.
- Set a new version and monotonically increasing build number in `pubspec.yaml` for every subsequent Play release.
- Prepare the Play listing: app name, short/full descriptions, screenshots, 512×512 store icon, feature graphic, category, contact details, and a public privacy-policy URL. Complete Data safety, content rating, target audience, ads, and app-access declarations accurately in Play Console.

## Build and test

From the project root, run `flutter pub get`, `flutter analyze`, and `flutter test`. Resolve any failures before release. Build the Play Store Android App Bundle with `flutter build appbundle --release`; the bundle is created at `build/app/outputs/bundle/release/app-release.aab`.

The release build now requires the configured upload key rather than falling back to the debug key. Upload the `.aab` to an internal testing track first, install it through Play testing, and verify the full release build on supported devices before promoting it to production. Play App Signing will manage the app-signing key; the locally configured key is the upload key.

## Submit

In Play Console, create a release on the internal testing track, upload the AAB, review Play's bundle/device compatibility and policy checks, add testers, and roll out to internal testing. Complete any required account testing steps shown in Console (new personal developer accounts can have a mandatory closed-testing period). After testing, create the production release, complete all outstanding dashboard declarations, and submit it for review.

Google's current target API policy: https://support.google.com/googleplay/android-developer/answer/11926878