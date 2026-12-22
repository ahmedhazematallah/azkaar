---
name: update-flutter-version
description: Update a Flutter app's release version or build number in pubspec.yaml for a new release, a rebuild, or syncing an existing bundle. Excludes SDK and dependency upgrades.
---

Use the app's top-level `version: MAJOR.MINOR.PATCH+BUILD` in `pubspec.yaml` as the source of truth.

1. Read the current version. Check available release evidence such as Git history, versioned folders under `releases/`, and any store build numbers the user provides. A missing build suffix does not mean this is the first build.
2. Follow the requested version or bump type. For a generic version bump default to patch. Reset lower components on minor or major bumps. Keep the public version for a build-only bump.
3. For a new build, increment the highest known numeric build number, including across version changes. Honor a higher explicit number. Flag conflicts with previously used numbers before reusing one. When syncing an existing artifact, copy its exact verified version and build without incrementing again. Leave an already matching version unchanged.
4. Edit only the top-level version field. Preserve comments and unrelated edits. Avoid command-line version overrides and duplicate native version constants. Flag native overrides if they prevent Flutter's values from taking effect.
5. Read back the value, review the diff, and report the old and new versions. If a release build was requested, use the project's release workflow (for Azkaar Android bundles, `./build_android_release.sh aab`) and verify the resulting version name and code against the pubspec. A version edit alone does not require building or uploading.

For example, a patch bump from `1.7.0+9` gives `1.7.1+10` and a build-only bump gives `1.7.0+10` when 9 is the highest known build.
