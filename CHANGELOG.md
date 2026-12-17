# Changelog

All notable changes to this project. Format: [Keep a Changelog](https://keepachangelog.com/de/1.1.0/),
versions: [Semantic Versioning](https://semver.org/lang/de/).

## [Unreleased]

### Added

- MIT license and a public README for the open-source repository.
- Legal notice (Impressum) page under Profile, readable offline; name and two emails, no postal address.
- About page: "Source code on GitHub" tile opens the public repository in the system browser, only on tap.
- Converter `tools/convert_sandstein.dart` turns the sandsteinklettern.de export into a route import file (debug import, private use only).
- A route file in the local, gitignored folder `assets/private/` is imported automatically at app start; the sample routes are then removed (except those with tours).

### Changed

- Pitches (Seillängen) removed everywhere: the route data has no pitch counts. The database drops `routes.pitches` (schema v6, existing tours and routes are kept). Route import files and backups that still contain `pitches` import fine; the field is ignored and no longer written.
- A new install starts empty: no sample routes, tour or partner any more.

- App renamed to Sandsteinbuch; app identifier is now `de.sandsteinbuch.app`. Existing local installs are treated as a new app: export a backup first (the old app cannot hand its data over automatically).
