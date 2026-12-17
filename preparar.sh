#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if ! [ -d android ] || ! [ -f android/gradlew ]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  flutter create --platforms=android --org mx.viajamx --project-name viajamx --no-pub "$tmp"
  cp -R "$tmp/android" .
  cp "$tmp/.metadata" .
  sed -i.bak 's/android:label="viajamx"/android:label="VIAJAMX"/' android/app/src/main/AndroidManifest.xml
  rm -f android/app/src/main/AndroidManifest.xml.bak
fi
flutter pub get
if ! [ -f android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml ]; then
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create
fi
