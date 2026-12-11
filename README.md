# VYOM — AR Sky Explorer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart)](https://dart.dev/)

**VYOM** (`arsky`) is a Flutter augmented-reality celestial sky explorer combining real-time device orientation sensors, GPS observer coordinates, camera passthrough, and a bundled local astronomical calculation package (`packages/astronomy`).

---

## Key Architecture & Features

- **Clean Layered App Structure**:
  - `lib/services/` — `AstronomyService`, `LocationService` (`geolocator`), and `SensorService` (`sensors_plus`).
  - `lib/application/` — `SkyStateProvider` reactive state layer using `provider`.
  - `lib/domain/` & `lib/core/` — Coordinate transformations and celestial domain models.
  - `lib/features/home/` — Interactive camera-backed sky viewport (`camera`) and runtime permission flows (`permission_handler`).
  - `lib/l10n/` — Built-in Flutter localization support.
- **Bundled Astronomy Engine (`packages/astronomy/`)**: Local Dart astronomical computation without relying on continuous cloud polling.

---

## Getting Started

```bash
flutter pub get
flutter run
```

To verify tests and static analysis:
```bash
flutter analyze
flutter test
```

---

## License

MIT License — Copyright (c) 2026 Yogesh Kumar. See [LICENSE](LICENSE).
