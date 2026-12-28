# PocketQuest

<img src="docs/release/store-assets/icon-512.png" width="96" alt="PocketQuest app icon: Pip, a smiling sprout with a pocket">

**Make every coin count.** A private expense and income journal (Hisab Khatta) for Android, built with Flutter.

It records money; it never moves it. No payments, loans, investments or cash rewards. No account, ads or tracking. The app does not ask for internet access, and records stay encrypted on the device. For people aged 15 and over.

## Install

Download the APK from [Releases](https://github.com/AkifNaveed12/PocketQuest/releases/latest) and open it on Android 7.0 or later. Android will ask you to allow installs from your browser.

## Features

- Income and expenses with notes, categories, search and filters, in PKR, USD, GBP or EUR
- Insights by week, month and year
- Monthly budgets, including copying last month's
- Savings goals
- Pip, a companion that grows with your recording habit
- Encrypted backup and restore, CSV export and app lock

Login, Sign Up and Forgot Password can be seen in Settings but are switched off in this version.

| Document | Contents |
|---|---|
| [PRIVACY.md](PRIVACY.md) | Privacy policy |
| [Idea.md](Idea.md) | Product scope and rules |
| [planning.md](planning.md) | Architecture, dependencies, security, testing, release |
| [design.md](design.md) | Screens and design system |
| [docs/release](docs/release/README.md) | Google Play listing, declarations and remaining steps |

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

After changing Pip, redraw the icons with `flutter test tool/render_icons.dart`.

Changes reach `main` through pull requests with all CI checks passing. Never commit keys, keystores, `.env` files or real financial records.
