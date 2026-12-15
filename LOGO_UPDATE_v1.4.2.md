# GENETIC 4114 Logo Update — v1.4.2

- Android launcher icon now uses the supplied blue cross / gold flame / community emblem.
- Added `assets/images/genetic_logo_mark.png` as a reusable standalone logo asset.
- The existing login cover was retained because it already contains the same emblem and GENETIC 4114 wordmark; no unrelated layout or color changes were made.
- `pubspec.yaml` includes the new reusable asset.
- To apply the launcher icon to Android, run `flutter pub get` then `dart run flutter_launcher_icons`.
- Build a new APK/AAB and install it as an update. Existing installed APKs do not change automatically.
- This package is source-only; no APK was built in this environment.
