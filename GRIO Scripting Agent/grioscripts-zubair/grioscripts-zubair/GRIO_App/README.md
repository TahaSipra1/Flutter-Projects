# GRIO — Native Flutter Android Application

Native Flutter Android migration of the **GRIO Platform-Native Anti-Slop Content Engine**, preserving 100% of the original Next.js + Python AI backend and 14 platform generators without modifying any files outside `GRIO_App/`.

## Architecture

- **State Management:** Riverpod (`flutter_riverpod`)
- **Navigation:** `go_router` with persistent bottom navigation shell
- **Networking & SSE:** `dio` + custom UTF-8 Server-Sent Events parser (`SseClient`)
- **Security:** `flutter_secure_storage` (no database credentials or LLM API keys stored in the mobile app)
- **Design System:** Material Design 3 implementing `DESIGN.md` Apple-Grade Dark UI (`#121212` canvas, `#1C1C1C` surface, `#242424` elevated, `#1D8CD8` accent)

## Quick Start

1. Start the existing GRIO Next.js + PostgreSQL + Python AI backend in the repository root (`npm run dev`).
2. Run the Flutter app:
   ```bash
   cd GRIO_App
   flutter pub get
   flutter run
   ```
3. In **Settings**, set your backend API URL (defaults to `http://10.0.2.2:3000` for the Android Emulator, or use your machine's LAN IP for physical Android devices) and tap **Save & Test Backend Connection**.

## Verification Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Documentation

- [Migration Report](docs/MIGRATION_REPORT.md)
- [Progress Log](docs/PROGRESS.md)
- [Feature Checklist](docs/FEATURE_CHECKLIST.md)
