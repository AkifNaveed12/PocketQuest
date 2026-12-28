# PocketQuest

Mobile application for the calculation (Hisab Khatta): a private, offline-first expense and income journal for Android, built with Flutter.

It records money; it never moves it. No payments, loans, investments or cash rewards. Records stay on the device.

**Status:** foundation only. The app opens to a blank shell; features are not built yet.

| Document | Contents |
|---|---|
| [Idea.md](Idea.md) | Product scope and rules |
| [planning.md](planning.md) | Architecture, dependencies, security, testing, release |
| [design.md](design.md) | Screens and design system |

## Develop

Needs Flutter 3.44.1 and Android SDK 36.

```bash
flutter pub get --enforce-lockfile
flutter analyze --fatal-infos
flutter test
flutter test integration_test -d <device-id>
flutter build apk --release
bash tool/check_release_apk.sh build/app/outputs/flutter-apk/app-release.apk
```

Changes reach `main` through pull requests with all CI checks passing. Never commit keys, keystores, `.env` files or real financial records.
