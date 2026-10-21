#!/usr/bin/env sh
set -eu
if ! command -v flutter >/dev/null 2>&1; then
  echo 'Flutter SDK is required: https://docs.flutter.dev/get-started/install' >&2
  exit 1
fi
flutter create --platforms=android,ios --project-name foreverlife_mobile .
flutter pub get
flutter analyze
flutter test
printf '\nReady: flutter run\n'
