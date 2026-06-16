# Geo Todo

A Flutter mobile app that consolidates **all your everyday activities** — tasks, events, shopping, restaurants, shows, books, learning, and travel — into one place, **geo-tagged** with location and **optionally illustrated** with photos or AI-generated images via Google Gemini.

## Features

- **Eight built-in categories** with icons and colors:
  - 📋 **Tasks** — generic todos
  - 📅 **Events** — concerts, meetups, appointments
  - 🛒 **Shopping** — items to buy, stores to visit
  - 🍜 **Eat** — restaurants, recipes, dishes to try
  - 🎬 **Watching** — movies, shows, videos
  - 📚 **Books** — reading list, book notes
  - 🎓 **Learning** — courses, skills, topics
  - ✈️ **Travel** — places, trips, itineraries
- **Geo-tagging** — attach precise coordinates and a resolved address to every activity, with a built-in map picker and a full map view.
- **Photos** — attach images from the camera or gallery.
- **AI image generation** — describe a scene and have Google Gemini (Imagen 3) generate an image for the activity. The prompt is auto-refined by Gemini Flash for better results.
- **Local-first** — all data lives in Hive boxes on your device. No accounts, no cloud sync.
- **Polished UI** — Material 3, light & dark themes, staggered animations, and category-tinted components.

## Screenshots

*(add your own — drop images into `docs/screenshots/` and link them here)*

| Home | Add Activity | Map |
| --- | --- | --- |
| _placeholder_ | _placeholder_ | _placeholder_ |

## Getting Started

### 1. Prerequisites

- Flutter SDK ≥ 3.10 (`flutter --version`)
- Dart SDK (bundled with Flutter)
- iOS toolchain (Xcode) and/or Android toolchain (Android Studio + SDK)

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Get a Gemini API key (optional but recommended)

1. Go to https://aistudio.google.com/app/apikey and create a free key.
2. Either:
   - **Add it inside the app** — open *Settings* → paste the key → tap *Save*, **or**
   - **Hard-code it locally** — copy `lib/config/api_config.dart.example` to `lib/config/api_config.dart` and paste your key. (This file is git-ignored.)

The app will work without a key; you simply won't be able to generate images.

### 4. Run

```bash
flutter run
```

For a specific platform:

```bash
flutter run -d ios
flutter run -d android
```

## Project Structure

```
lib/
├── config/         # App config, theme, API config (gitignored)
├── models/         # Hive-persisted data models + hand-written adapters
├── providers/      # ChangeNotifier state holders
├── services/       # Hive, location, image, Gemini singletons
├── screens/        # Home, Add/Edit, Detail, Map, Category, Settings
├── widgets/        # Reusable UI (cards, chips, empty state, map picker)
├── utils/          # Date formatting helpers
└── main.dart       # App entry point
android/            # AndroidManifest with permissions
ios/                # Info.plist with usage descriptions
assets/             # Bundled assets (empty by default)
```

## Permissions

| Permission | Why |
| --- | --- |
| Location (fine) | To attach a GPS coordinate to activities. |
| Camera | To attach photos to activities. |
| Photos / Media | To pick images from the gallery. |
| Internet | To fetch map tiles and call the Gemini API. |

These are requested at runtime only when first needed.

## Architecture

- **State management:** [`provider`](https://pub.dev/packages/provider) (ChangeNotifier pattern).
- **Local DB:** [`hive`](https://pub.dev/packages/hive) with hand-written `TypeAdapter`s — no `build_runner` step required, so the project compiles immediately after `flutter pub get`.
- **Maps:** [`flutter_map`](https://pub.dev/packages/flutter_map) with OpenStreetMap tiles (no Google Maps API key needed).
- **Gemini API:** raw `http` calls to `generativelanguage.googleapis.com` for both Imagen 3 (image generation) and Gemini Flash (prompt refinement).
- **Image picking:** [`image_picker`](https://pub.dev/packages/image_picker) + `path_provider` to copy images into the app's documents directory.

## Build for release

```bash
flutter build apk --release            # Android
flutter build appbundle --release      # Android (Play Store)
flutter build ios --release            # iOS (open Runner.xcworkspace in Xcode)
```

## License

MIT — see `LICENSE`.
