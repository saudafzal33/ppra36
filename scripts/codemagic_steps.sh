#!/usr/bin/env bash
set -euo pipefail

echo "== Ensure Android platform exists =="
if [ ! -d "android" ]; then
  flutter create . --platforms=android --org com.strucarch.ppra
fi

echo "== Get dependencies =="
flutter pub get

echo "== Generate app icons =="
dart run flutter_launcher_icons || true

echo "== Analyze (non-fatal warnings) =="
flutter analyze --no-fatal-warnings --no-fatal-infos

echo "== Build release APK =="
flutter build apk --release

echo "== Copy artifact =="
cp build/app/outputs/flutter-apk/app-release.apk PPRA_Navigator_release.apk
echo "APK: PPRA_Navigator_release.apk"
