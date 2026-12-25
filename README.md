# Scroll Azkaar - Islamic Supplications App

A premium Flutter application for daily Islamic Azkar, featuring a modern "Shorts-style" vertical scroll interface and a beautiful Islamic aesthetic.

## Features

- **Premium Islamic Design**: Dark emerald theme with gold accents and high-quality Islamic geometric pattern background.
- **Social Media Style Scroll**: Vertical PageView for a seamless browsing experience.
- **Glassmorphism UI**: Frosted-glass style cards for maximum readability and a premium feel.
- **Multilingual Support**: Available in Arabic, English, French, German, Japanese, and Chinese.
- **Customizable Experience**:
  - Preview and select Noto Naskh Arabic (default) or Noto Kufi Arabic in Settings. Both fonts work offline, and the app remembers your choice.
  - Adjust font size dynamically (persists across sessions).
  - Toggle between "Counter Mode" and "Scroll Mode" (default).
- **Progress Tracking**: Real-time progress visualization using a sleek pie chart.
- **Dynamic Counter**: Animated circle counter with haptic-like visual feedback.
- **Automatic Reset**: Returning to the start of the list resets your progress for a new session.

## Screenshots

The app features a sophisticated dark emerald background with elegant Arabic typography and localized UI controls.

## Build and Installation

### Web
To build for web:
```bash
flutter build web
```

### Android
Configure your upload key in `~/android-keys/azkaar/key.properties` using the [signing instructions](PLAY_STORE_PUBLISHING.md#before-building). Then run one of these commands from the project root.

```bash
./build_android_release.sh       # Installable APK
./build_android_release.sh aab   # Google Play App Bundle
./build_android_release.sh both  # Both formats
```

The script uses the version from `pubspec.yaml` to save files such as `releases/1.6.2+8/scroll_azkaar-1.6.2+8.apk` and the matching `.aab`. Rebuilding the same version replaces the selected formats. Git ignores `releases/`, and `flutter clean` leaves it intact.

#### Release from GitHub
Bump `version` in `pubspec.yaml` on `main`, then run **Actions → Android release → Run workflow**. It tests, builds and signs the APK and AAB, then publishes them as a GitHub release. The signing key is stored as secrets in the `release` environment, which only `main` can use. Upload the AAB to Play Console yourself.

## Credits
Azkar content sourced from [Azkaar Tripod](https://azkaar.tripod.com/azkar.htm).
Designed and built with ❤️ by Antigravity.
