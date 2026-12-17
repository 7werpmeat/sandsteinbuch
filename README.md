# Sandsteinbuch

Sandsteinbuch is a digital climbing logbook ("Tourenbuch") with statistics for climbers in
Saxon Switzerland (Elbsandsteingebirge). It works offline-first on iOS, Android, macOS,
Windows and Linux and is built with Flutter. There is no login and no account: all data
stays on the device.

## Stack

Flutter, Riverpod, GoRouter, Material 3, Drift (local SQLite), German/English ARB
localization.

## Setup and run

```bash
flutter pub get
flutter run
```

Configuration, if any, lives outside the repository. Never commit credentials.

## Test

```bash
dart format lib test
flutter analyze
flutter test
```

## Data

The sample routes are invented. Real route data is not part of this repository and must
not be added to it. Route files follow the format in the import code
(`lib/features/routes/domain/route_import_formats.dart`).

## License

MIT (see the LICENSE file), © 2026 Alexander Zimmer.
