#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

usage() {
  echo "Usage: ./build_android_release.sh [apk|aab|both] (default: apk)"
}

target=${1:-apk}
if (( $# > 1 )); then
  usage >&2
  exit 2
fi
case "$target" in
  apk|aab|both) ;;
  -h|--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

if [[ ! -r "$HOME/android-keys/azkaar/key.properties" && ! -r android/key.properties ]]; then
  echo "Release signing requires ~/android-keys/azkaar/key.properties or android/key.properties. See PLAY_STORE_PUBLISHING.md." >&2
  exit 1
fi

if ! command -v flutter >/dev/null; then
  echo "Flutter is missing from PATH." >&2
  exit 1
fi

version=$(awk '/^version:/ {print $2; exit}' pubspec.yaml)
version=${version//[\"\']/}
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.-]+)?(\+[0-9]+)?$ ]]; then
  echo "Expected a version like 1.6.2+8 in pubspec.yaml." >&2
  exit 1
fi

collect_release() {
  local source=$1
  local destination="releases/$version/scroll_azkaar-$version.${source##*.}"
  mkdir -p "releases/$version"
  cp "$source" "$destination"
  echo "Saved $destination"
}

flutter pub get
if [[ "$target" == apk || "$target" == both ]]; then
  flutter build apk --release --no-pub
  collect_release build/app/outputs/flutter-apk/app-release.apk
fi
if [[ "$target" == aab || "$target" == both ]]; then
  flutter build appbundle --release --no-pub
  collect_release build/app/outputs/bundle/release/app-release.aab
fi
