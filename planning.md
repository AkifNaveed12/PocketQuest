# PocketQuest — Engineering, Security, Testing & Release Plan
**Version:** 1.0 | **Date:** 28 December 2026 | **Status:** Implementation blueprint, not implemented or release-approved  
**Read first:** [Idea.md](Idea.md), then [design.md](design.md).  
**Stack:** Flutter + Dart, Riverpod, GoRouter, Drift/SQLite, Supabase/PostgreSQL, GitHub Actions, Android/Google Play.

## 1. Architecture decision record
- **ADR-001:** Native Flutter UI and Dart, Android first; no embedded web app, no backend business logic in widgets.
- **ADR-002:** Feature-first modular architecture with presentation/application/domain/data boundaries, simple enough for small team. Dependency direction: presentation -> application/domain interfaces; data implements domain contracts; composition root injects real adapters.
- **ADR-003:** V1 local-first and authentication-free. Drift encrypted SQLite is the authoritative financial data store. Supabase cloud schema/configuration is prepared, not personal cloud storage in this release.
- **ADR-004:** Money is integer minor units across all layers; never use double for ledger arithmetic. UUIDs for entities, explicit timestamp/date/currency semantics.
- **ADR-005:** Database migrations, RLS/security, data export and release checks are first-class deliverables; no temporary unsecured development defaults in production.
- **ADR-006:** Only essential dependencies; no Firebase Auth, Google Sign-In, ads, billing, banking APIs, SMS access, tracking or payment SDK in V1. Supabase client is dormant in offline-default release.
- **ADR-007:** Theme and reusable UI components from design.md. Original assets only; responsive/adaptive layout, optional gamification and accessibility.
- **ADR-008:** Use app's native SQLite encryption from first schema, not plaintext migration later. Independently encrypted user backup with explicit export/restore.

## 2. Development environment and toolchain

### Install and verify
- Install Flutter stable from the [official SDK archive](https://docs.flutter.dev/install/archive); select stable build whose bundled Dart SDK meets package requirements (candidate constraints below require Dart >=3.12). Pin the exact locally verified Flutter version in CI and developer documentation. Do not install preview toolchain just to satisfy latest packages; choose older compatible stable versions if needed.
- Android Studio + Android SDK, platform-tools, emulator/device, JDK supported by selected Gradle/AGP, Kotlin/NDK per Flutter and native dependencies; check Android API 36 platform and 16 KB page-size test environment.
- Git, GitHub, VS Code or Android Studio with Flutter/Dart extensions, Supabase CLI/dev project, Docker for local Supabase if chosen. GitHub CLI optional.
- Run:
```bash
flutter --version
dart --version
flutter doctor -v
flutter devices
flutter create --org com.example pocketquest
cd pocketquest
flutter pub get
```
Replace **com.example** with owner-approved unique reverse-domain before initial Play upload (example com.looponics.pocketquest only if brand/domain ownership is confirmed). Package ID is not the display name and changing it after publication generally creates a different app. Do not reserve a domain or publish without approval.
- Use generated Android Gradle files; configure `compileSdk` at least target SDK and `targetSdk >=36` for current standard mobile submission. Do not blindly copy Gradle/JDK/AGP values from old tutorials; use verified stable Flutter template and dependency compatibility.
- Set `minSdk` using all selected plugin/native library requirements; suggested API 24 only if resolved packages support it. Record exact versions and tested device matrix. Android 16 KB compatibility must be verified for all bundled .so libraries.

### Proposed project structure
```text
pocketquest/
  Idea.md
  planning.md
  design.md
  README.md
  AGENTS.md                       # implementation rules; owner-approved
  pubspec.yaml
  pubspec.lock                    # commit for the application
  analysis_options.yaml
  l10n.yaml
  .gitignore
  .github/workflows/
    ci.yml
    release.yml
  android/
  assets/
    branding/                     # logo, adaptive foreground, splash
    fonts/                        # licensed locally bundled font files + license
    illustrations/                # original Pip art, onboarding illustrations
    animations/                   # optional approved Rive asset
  lib/
    main.dart                     # bootstrap + ProviderScope + app
    app/
      app.dart
      router.dart
      bootstrap.dart
      app_config.dart
    core/
      design_system/
        tokens.dart
        theme.dart
        typography.dart
        widgets/
      database/
        app_database.dart
        tables/
        daos/
        migrations/
        database_key_service.dart
        database_factory.dart
      money/
        money.dart
        currency_registry.dart
        amount_parser.dart
        money_formatter.dart
      time/
        calendar_policy.dart
        period.dart
        clock.dart
      security/
        secure_storage_service.dart
        app_lock_service.dart
      backup/
        backup_codec.dart
        csv_exporter.dart
        backup_repository.dart
      errors/
        app_failure.dart
      config/
        feature_flags.dart
      l10n/
        app_en.arb
    features/
      onboarding/{presentation,application,domain,data}/
      profile/{presentation,application,domain,data}/
      dashboard/{presentation,application,domain,data}/
      transactions/{presentation,application,domain,data}/
      categories/{presentation,application,domain,data}/
      insights/{presentation,application,domain,data}/
      budgets/{presentation,application,domain,data}/
      goals/{presentation,application,domain,data}/
      quest/{presentation,application,domain,data}/
      achievements/{presentation,application,domain,data}/
      settings/{presentation,application,domain,data}/
      data_management/{presentation,application,domain,data}/
      privacy/{presentation}/
    cloud/
      supabase_client_factory.dart
      public_config_repository.dart
      future_sync_contract.dart
  supabase/
    config.toml
    migrations/
    tests/
    seed.sql                     # synthetic data only; exclude real private records
  test/
    unit/
    widget/
    database/
    fixtures/
  integration_test/
    critical_journey_test.dart
    lifecycle_offline_test.dart
    export_restore_test.dart
  docs/
    adr/
    qa/
    policy/
    release/
```
Do not generate empty layers just to satisfy folder names. Start small, split when reuse/complexity requires. Shared money/date rules live in core/domain; prohibit cyclic feature imports.

## 3. Dependencies & proposed pubspec.yaml
Package version candidates were individually checked on official pub.dev pages on 28 December 2026. **Individual availability is not a tested compatibility lock**. Flutter/Dart is not installed in the spec-authoring environment, so the solver and native build have NOT been run. The developer must run `flutter pub get`, inspect `flutter pub deps`, test and commit the resulting lockfile. If conflict, select stable compatible versions with changelog review; do not use arbitrary overrides or downgrade security just to compile. The sample includes no ads/auth/analytics SDK. Prefer first-party Flutter features over extra packages.

### Runtime packages
| Package | Candidate | Purpose / when to use |
|---|---:|---|
| flutter_riverpod | ^3.5.0 | Provider-based DI, immutable async feature state, repository injection |
| go_router | ^18.2.1 | Declarative navigation and shell route |
| drift | ^2.36.0 | Typed/reactive SQLite DAO, queries, transactions |
| sqlite3 | ^3.9.4 | Native SQLite build hook, cipher-enabled library for encryption |
| path_provider | ^2.1.7 | App-private database and temporary files |
| path | ^1.9.1 | Safe path joins |
| supabase_flutter | ^2.18.6 | Supabase adapter for explicitly enabled read-only public config/future sync; no Auth in V1 |
| fl_chart | ^1.3.2 | Bar/donut charts, semantics supplied by our widgets and accompanying list |
| intl | SDK compatible | Date and currency formatting; Flutter localization SDK may pin version |
| uuid | ^4.7.0 | Stable record IDs generated locally; never treat as authorization |
| flutter_secure_storage | ^11.2.0 | Keystore-backed storage of database key, not financial records themselves |
| local_auth | ^3.0.4 | System biometric/device credential flows; confirm Android integration config |
| cryptography | ^2.9.0 | Reviewed cryptographic primitives for encrypted backup; no hand-rolled crypto |
| file_picker | ^13.6.3 | OS picker for import, explicit user-selected backup file |
| share_plus | ^13.3.1 | User-initiated share/export; inspect required toolchain |
| url_launcher | ^6.3.3 | Public privacy policy/support links |
| package_info_plus | ^10.2.2 | App version/build in About & support info |
| flutter_localizations | Flutter SDK | Externalize text and support future localization |

Optional candidates: `drift_flutter ^0.3.1` only if its connection flow is compatible with the encryption approach (do not add both database factories unnecessarily); `rive ^0.15.0` only after approved original .riv asset, package/native runtime validation and 16 KB tests. Flutter implicit animations + locally bundled PNG/WebP are the simpler V1 fallback. `intl` stable observed 0.20.3, but use SDK-compatible constraint and lockfile instead of forcing a conflict.

### Development and test
| Package | Candidate | Purpose |
|---|---:|---|
| flutter_test | Flutter SDK | Unit/widget/golden tests |
| integration_test | Flutter SDK | Device integration flows |
| flutter_lints | ^6.0.0 | Static analysis |
| build_runner | ^2.17.2 | Drift code generation |
| drift_dev | ^2.36.0 | Drift generator + migration verification |
| mocktail | ^1.0.5 | Mock contracts selectively; prefer fakes where possible |
| flutter_launcher_icons | ^0.14.4 | Generate app/adaptive icons from actual original assets |
| flutter_native_splash | ^2.4.8 | Generate native splash, Android 12+ setup; optional if native manually configured |

### Starter pubspec.yaml

Paste/modify only after selecting a compatible Flutter stable SDK. Create asset files/directories first; uncomment actual approved fonts/assets after they exist. Put generated splash/icon config in separate files or include tool-specific sections once reviewed. Do not make network fonts a runtime dependency. The app package is not published to pub.dev.

```yaml
name: pocketquest
description: A private, offline-first gamified personal money journal.
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=3.12.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  flutter_riverpod: ^3.5.0
  go_router: ^18.2.1
  drift: ^2.36.0
  sqlite3: ^3.9.4
  path_provider: ^2.1.7
  path: ^1.9.1
  supabase_flutter: ^2.18.6
  fl_chart: ^1.3.2
  # Let the Flutter localization SDK select its compatible intl version.
  intl: any
  uuid: ^4.7.0
  flutter_secure_storage: ^11.2.0
  local_auth: ^3.0.4
  cryptography: ^2.9.0
  file_picker: ^13.6.3
  share_plus: ^13.3.1
  url_launcher: ^6.3.3
  package_info_plus: ^10.2.2
  # Optional, not enabled until validated and a licensed original asset is ready:
  # rive: ^0.15.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.17.2
  drift_dev: ^2.36.0
  mocktail: ^1.0.5
  flutter_launcher_icons: ^0.14.4
  flutter_native_splash: ^2.4.8

# Drift + sqlite3 v3 native encrypted database; verify effective cipher at runtime.
hooks:
  user_defines:
    sqlite3:
      source: sqlite3mc

flutter:
  uses-material-design: true
  generate: true
  # Uncomment only when real, reviewed files exist.
  # assets:
  #   - assets/branding/
  #   - assets/illustrations/
  #   - assets/animations/  # only if Rive used
  # fonts:
  #   - family: PlusJakartaSans
  #     fonts:
  #       - asset: assets/fonts/PlusJakartaSans-Regular.ttf
  #         weight: 400
  #       - asset: assets/fonts/PlusJakartaSans-Medium.ttf
  #         weight: 500
  #       - asset: assets/fonts/PlusJakartaSans-SemiBold.ttf
  #         weight: 600
  #       - asset: assets/fonts/PlusJakartaSans-Bold.ttf
  #         weight: 700
```

Suggested `analysis_options.yaml`: include `package:flutter_lints/flutter.yaml`; enable strict-casts and strict-inference after resolving generated code compatibility; do not blanket-ignore warnings. Standard development commands:
```bash
flutter pub get
flutter pub deps
flutter pub outdated
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
flutter test
flutter test integration_test -d <device-id>
flutter build appbundle --release
```
Only run generator commands on intended project files, review deletes/diffs. Do not run `flutter pub upgrade --major-versions` during release without tests. Commit generated Dart outputs consistently according to repository policy; verify CI reproducibility.

## 4. Application bootstrap, state and navigation
1. `WidgetsFlutterBinding.ensureInitialized()`; load immutable configuration; never depend on network.
2. Resolve secure key state. If new install and database absent, create random key; if database exists but key missing/unavailable, show recovery/restore flow; **do not generate a replacement key or silently clear the database**.
3. Initialize encrypted database worker, verify cipher support and perform migrations. Failure goes to safe error UI.
4. Read local preferences, apply theme, lock status and onboarding completion.
5. Start `ProviderScope`, `MaterialApp.router`, localization and design system.
6. Supabase adapter initialized only for explicitly enabled, approved public content mode; startup and ledger never wait on it.
7. When app lock enabled, route guard requires successful device credential before showing sensitive content. Re-check lifecycle resume according to settings; block pending deep route and avoid sensitive recent-app preview where feasible. Route guards cannot replace database security.

### State ownership
- App configuration and preferences: local repository + Riverpod providers.
- Transactions: database stream and repository canonical truth; form controller owns transient draft and validation; disable submit while save pending; write once with UUID/idempotency.
- Analytics: parameterized queries/providers by date/type/category; avoid recomputing whole ledger in widget build.
- Budgets/goals/XP: independent repositories with business rules, atomic operations using shared database transactional boundaries.
- Errors: typed AppFailure (validation/storage/permission/cipher/unlock/import/config) translated to safe copy, never show raw exception, SQL, note or key.
- Navigation: go_router stateful shell for Home/Ledger/Insights/Quest; central add action pushes form, not a fifth independently persistent route tab; settings via dashboard. Routes defined in design.md; unknown ID returns not-found screen with back link.

## 5. Local schema and invariants
Define Drift tables, generated code, indices, foreign keys and schema version. SQL below is a logical dictionary, not production migration code.

| Table | Fields (minimum) | Constraints / indexes |
|---|---|---|
| ledger_profile | id TEXT PK; display_name TEXT?; currency_code TEXT; currency_scale INT; opening_minor INTEGER; initial_date TEXT; created_at_utc INTEGER; updated_at_utc INTEGER | single local profile/ledger; supported code & scale; signed opening amount bounds |
| settings | id TEXT PK; theme TEXT; locale TEXT; onboarding_done BOOL; companion_visible BOOL; app_lock_enabled BOOL; lock_on_resume BOOL; lock_timeout_seconds INT; updated_at_utc INTEGER | validated enums; no cryptographic key in SQLite settings |
| categories | id TEXT PK; type TEXT; name TEXT; normalized_name TEXT; icon_key TEXT; tone_key TEXT; is_archived BOOL; created_at_utc INTEGER; updated_at_utc INTEGER | income/expense check; unique(type, normalized_name); archive to preserve FK; index(type,is_archived) |
| transactions | id TEXT PK; category_id TEXT FK; type TEXT; amount_minor INTEGER; currency_code TEXT; occurred_at_utc INTEGER; local_date TEXT; utc_offset_min INTEGER; title TEXT; note TEXT?; created_at_utc INTEGER; updated_at_utc INTEGER | positive bounded amount; matching category type enforced by validation/DB strategy; index(local_date,occurred_at_utc,id); index(type,local_date); index(category_id,local_date) |
| budgets | id TEXT PK; period_month TEXT YYYY-MM; scope TEXT overall/category; category_id TEXT? FK; limit_minor INTEGER; currency_code TEXT; is_archived BOOL; created_at_utc INTEGER; updated_at_utc INTEGER | positive; partial unique index(period_month) for active overall + partial unique(period_month,category_id) for active category; validate scope/category consistency and archive handling |
| goals | id TEXT PK; title TEXT; target_minor INTEGER; currency_code TEXT; target_date TEXT?; icon_key TEXT; is_archived BOOL; created_at_utc INTEGER; updated_at_utc INTEGER | positive target; no money mutation |
| goal_entries | id TEXT PK; goal_id TEXT FK; direction TEXT contribution/withdrawal; amount_minor INTEGER; local_date TEXT; occurred_at_utc INTEGER; memo TEXT? | positive; validate withdrawals inside atomic transaction; index(goal_id,occurred_at_utc) |
| xp_events | id TEXT PK; award_key TEXT UNIQUE; event_type TEXT; points INTEGER; local_period TEXT; rule_version INT; created_at_utc INTEGER | idempotent keys; positive; no currency conversion |
| achievements | achievement_key TEXT PK; awarded_at_utc INTEGER; rule_version INT | unique; deterministic award logic |
| companion_state | id TEXT PK; equipped_outfit TEXT; updated_at_utc INTEGER | valid unlocked outfit; level derived from XP, not independent mutable balance |
| schema_meta | schema version as Drift schemaVersion plus optional backup format metadata | versioned migrations, never destructive by default |

No account email/password/session table in V1; no raw bank credentials. Local single-profile data is not remotely shared. Explicitly enable foreign keys for every connection, check consistency across transaction/category type and currency, constrain maximum amounts, aggregate with overflow guard. For future sync, maintain stable IDs and UTC updated_at; add server-managed owner_id/version/tombstone after authenticated architecture review, not speculative remote writes.

### Query and calculation contract
```
recorded_balance = opening_minor + sum(income_minor) - sum(expense_minor)
period_net = income_in_period - expense_in_period
budget_used = matching_expenses_in_period
budget_remaining = limit_minor - budget_used
goal_saved = sum(contributions) - sum(withdrawals)
goal_progress = goal_saved / target_minor (display only)
total_xp = sum(xp_events.points)
```
Never use goal contributions or XP in recorded balance. Use exact integer monetary aggregate; convert ratio to double only for graphical percentage/visualization. Currency formatting should display correct sign and decimals; manage Indian/Pakistani number grouping via chosen locale (test). Day grouping uses stored recorded local day; reporting filters use same calendar policy; test end-of-month, leap year, year boundaries, timezone travel, negative balance, empty data, rounding and large input.

### Migration and performance
- Initial migration seeds default categories, settings and only non-sensitive default values (no fake transactions in production).
- Version migrations sequentially; use Drift migration tooling; store snapshots/test each start version -> current, data row integrity, wrong key, low storage and rollback.
- Add indexes with measured query plans; use keyset pagination by (local date/timestamp, stable id), not load all rows into widget list; use DB isolate and batched writes; aggregate SQL by period/category. Avoid duplicate cached balance; treat summaries as derived.
- Export within one consistent read transaction/snapshot; import staged/validated then single atomic replace. Clear cache and reload streams after restore.

## 6. Supabase backend planning (secure by default)
### V1 deployment
1. Create separate dev/staging/production projects only after owners approve account/project resources; store migration files in version control. Do not claim deployment done merely because schema prepared.
2. Define future private schemas for profiles, categories, transactions, budgets, goals, goal entries, XP and achievements; include owner_id referencing auth.users, indexes on owner/date, appropriate constraints. Prefer not to expose until authenticated feature ships. No private data in public schema exposed to anon.
3. If public content mode is approved, create an isolated `public.app_config` or cosmetic catalog containing **only** app-version info/approved non-user content. Read published rows only. Default feature flag false; remote failure falls back to bundled data. No identifiers, telemetry or financial data.
4. Disable sign-up/login and all private sync UI and calls in V1. Store no local device identifier on remote server as identity. Do not use service role/client-generated secret workaround.
5. API keys: only publishable key can be bundled; it is public, not a protection mechanism. Keys using elevated privileges stay server-side. Never embed DB connection password, service role or secret key in Flutter, source, `--dart-define` or APK. Secret values configured privately for CI/deploy.
6. RLS on exposed tables, explicit grants aligned with policies, deny unauthenticated access, test service role use only in trusted migration/deployment context.
7. Maintain separate migrations/test data. No real tester financial record in seeds.
8. For purely local V1, keep required sync-adapter interface contract and private tables not exposed; Supabase code is inactive (no network requests). Any public config must be reviewed for actual Data Safety impact.

### Example future-only policy pattern
This is an illustrative migration pattern for a *later authenticated* transaction cloud table, not an open unauthenticated V1 deployment. Do not grant it until Auth/sync scope is approved and policy tests pass. Actual migration must include FK/currency/constraints and private schema decision.

```sql
-- Example: public.transactions_cloud exists and has owner_id uuid not null.
alter table public.transactions_cloud enable row level security;
revoke all on public.transactions_cloud from anon, authenticated;
-- V1: deny all client roles; do not create permissive policies.
-- Future authenticated release only, after review:
-- grant select, insert, update, delete on public.transactions_cloud to authenticated;
-- create policy "owner_select" on public.transactions_cloud for select to authenticated
--   using ((select auth.uid()) = owner_id);
-- create policy "owner_insert" on public.transactions_cloud for insert to authenticated
--   with check ((select auth.uid()) = owner_id);
-- create policy "owner_update" on public.transactions_cloud for update to authenticated
--   using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);
-- create policy "owner_delete" on public.transactions_cloud for delete to authenticated
--   using ((select auth.uid()) = owner_id);
```
Repeat least-privilege ownership for every related table; enforce same owner on FK relationships with composite keys/constraints or server validation. Prevent owner_id mutation. Test anonymous/no grant, user A cannot select/insert/update/delete B, cannot spoof owner or cross-reference categories/goals, deleted user handling, session expiry, idempotency and storage policies. Service role bypasses RLS, so do not use service keys in client.

### Future authentication/sync design (not V1)
- Owner-approved Supabase Auth (Google OAuth optional) with genuine JWT; secure session, logout and account deletion, updated policy and Data Safety. Anonymous sign-in is still authentication and not a substitute for agreed account recovery.
- User opt-in before transferring existing local ledger. Authenticated owner-only data; cloud deletion/export; no silent upload during onboarding.
- Offline outbox with unique mutation ID, monotonic entity revision/server timestamp and deterministic conflict rules; transactional application and deduplication; explicit delete tombstones; UI for conflict when both edits matter. Avoid “last write wins” silently losing notes; test concurrent devices.
- Rate limits, staging/prod separation, disaster recovery, backup/restore, monitoring without logs exposing financial records.

## 7. Local security, privacy and data handling
| Threat | Prevention / acceptance |
|---|---|
| Device lost or basic file extraction | App-private encrypted DB; secure storage key; optional OS app lock; verify wrong key fails and plaintext is not visible |
| App or SDK accidentally transmitting notes | Offline default, code/network audit, no telemetry SDK, test airplane mode & observed network traffic, no logs with note/financial data |
| Remote unauthorized access | Disabled private APIs, RLS/grants, no service key, future two-user tests |
| Corrupt database / migration | Verified backups, migration test matrix, avoid destructive reset, recovery UX |
| Malicious import | Strict bounded file format, authenticated encryption, schema version, typed parsing, foreign keys, transaction and confirmation; no filesystem path traversal |
| CSV formula execution | Escape formula-like user text for spreadsheet import including leading =,+,-,@/control characters, correct standard CSV quoting; separate numeric fields, warn exports are readable |
| Accidental duplicate saves / XP farming | In-flight guard and atomic unique IDs/award keys, transactional updates |
| App lock bypass | OS auth not app-managed PIN; failed/cancelled remains locked; guard resume and alternate routes; no bypass on auth error |
| Secret leak in Git/APK | .gitignore for secrets/signing/env; secret scan; scrub debug logs; least privilege CI |
| Misleading money/rewards UX | Explicit “recorded balance”, manual saving & non-redeemable XP, no bank/payment UI |

### Encryption key management & backup
- Generate high-entropy key using cryptographically secure RNG on new install; save in `flutter_secure_storage` with platform-appropriate configuration. Never derive DB key from fixed app constant or device ID. Do not persist plaintext key in preferences or log it.
- Use Drift native database in background with SQLite3MultipleCiphers build hook (see pubspec). Configure documented cipher/key before database queries. Verify encryption support at runtime in **release**, not debug assert alone. Guard key safely; test that wrong/no key cannot read DB and inspect artifacts for plaintext. Never fallback silently to unencrypted DB.
- Review selected cipher defaults and native package docs/implementation; test release DB, WAL/journals/temp/backups, 16 KB page-size builds; use standard library/protected storage. App-private storage and OS credential alone are not proof of encrypted database.
- Review Android automatic backup/restore rules; exclude financial database/secure-key material from OS backups where incompatible with intended design; test new install/restore/key loss. Do not promise secure erasure on flash storage.
- Portable backup: canonical typed versioned snapshot; encrypted authenticated payload using vetted library AES-GCM or equivalent AEAD and strong reviewed password-based KDF (e.g. Argon2id where supported; tune resource budget per current recommendations and test). Fresh random salt + nonce; include version/KDF parameters/encoding and validated, bounded header as authenticated metadata. Cap memory/iterations/file size on restore. Independent user passphrase, not DB key. No custom cipher. Separate approval/testing of actual chosen KDF parameters; don't hardcode unreviewed policy.
- Import: OS file selector, bound file size (proposed 50 MiB; measure), decrypt/authenticate, reject invalid version/format, invalid totals, foreign keys/duplicates/negative goals, show record counts and warning, confirm replace, transaction rollback, wipe temporary file on best effort, re-open and verify counts/totals. Never restore executable content.
- CSV export is user-initiated readable text; share warning, explicit selection, prevent formula injection. No hidden file uploads.
- Delete all: confirm twice for destructive action, close DB, delete database and sidecar files, remove relevant secure key, reset profile/XP and retest. Explain exported/OS/user-managed copies may remain.

### Android permissions and platform specifics
- No SMS, contacts, broad storage, camera, location, microphone, accessibility service or notification permission by default. OS file picker/share only when user requests. Biometric permission/config if required by local_auth; not mandatory for user.
- No Internet access for core operations; if optional Supabase/public policy web launch or SDK needs access, review actual release manifest; external browser handles policy URL. Do not claim “no network” until release traffic audit.
- Validate Android exported components, deep links, activity lifecycle, edge-to-edge insets, back gestures, R8/shrinker, secure storage provider/lifecycle, supported biometric and fallback, app lock when returning from external intents. Check no sensitive data in crash logs/screenshots.
- Audit all transitive dependencies, licenses and SDK disclosure. Remove unused SDKs and permissions. Recheck package advisories before each release.

## 8. Development skills & agent workflow
These are execution disciplines and proposed reusable repository skills, not claims that a Flutter-specific tool/plugin is installed. Follow actual available tool/skill instructions. Do not install arbitrary external skills or packages without owner approval; verify provenance and licenses. Suggested owner-created skills may be stored in `skills/<name>/SKILL.md` or the coding agent's supported skill convention.

| Skill / proposed ID | Inputs | Required output / quality gate |
|---|---|---|
| product-requirements | Idea.md, owner decisions | Acceptance criteria, scope decisions, no scope creep |
| mobile-ui-ux | design.md, visual reference, accessibility requirements | Original semantic mocks/components, not a visual clone; all 21 screens & states |
| flutter-dart-engineering | Flutter stable, pubspec, domain models | Null-safe typed Dart, reusable Material 3 widgets, no logic in UI |
| responsive-adaptive-ui | Breakpoints, routes, screen sizes | SafeArea, constraints, mobile/tablet nav, large text/reflow, RTL preparation |
| flutter-state-navigation | Router contract, repository interfaces | Riverpod providers, idempotent action state, GoRouter shell/guards |
| finance-domain-accuracy | money/calendar rules | Integer money, invariant tests, exact periods and balances, no misleading UX |
| drift-sqlite-database | logical schema, migration history | Typed tables/DAOs, indexes, transactions, migration tests, encrypted DB |
| supabase-postgres-rls | Supabase schema, data boundary | Versioned migrations, explicit grants, deny-by-default, authorization tests |
| app-security-privacy | threat model, Android manifest, privacy | Encryption/keys, auth lifecycle, import/export hardening, no leaks |
| flutter-testing-qa | requirements IDs, fixtures, actual devices | Unit/widget/golden/integration tests, regression evidence and bug log |
| flutter-performance | large synthetic dataset, devices | Profile traces, query/pagination improvements, release budgets |
| accessibility-audit | typography/colors, semantics, device readers | Contrast, tap targets, readable charts, reduced motion, real device audit |
| motion-character-design | Pip identity and XP rules | Original assets, subtle motion/fallback, no money reward mechanics |
| git-ci-cd | branch policy, CI runner | PR-only workflow, analysis/tests, lockfiles, reproducible artifacts and secret protection |
| google-play-release | policy sources, approved AAB, declarations | Pre-launch checks, tester plan, accurate forms, review evidence |
| technical-documentation | three specs + completed implementation | README setup, ADRs, change log, test instructions, known limitations |

**Actual design tools/skills, when available and requested:** Figma design tooling can use `figma:figma-use` and `figma:figma-generate-design` for editable screen mockups; `figma:figma-generate-library` for an approved component library; `figma:figma-add-prototyping` for user flows; `figma:figma-spec` for handoff; `work-visualize:visualize` for in-conversation preview. Use each only for its specific deliverable and read its current guidance; Figma is optional, not a runtime dependency. No claim these tools produced an editable Figma file here.

### Agent implementation instructions
- Read all 3 documents first; propose a module-by-module plan and ask about unresolved owner-only choices. Implement one bounded milestone at a time and show actual changed files/tests.
- No agent self-credit or adding itself as a Git contributor in app metadata; never forge user authorship or fabricate test results.
- Keep architecture within Flutter/Dart/Supabase; local SQLite supports offline design. Do not add unrelated web stacks/payment/auth/analytics without approval.
- No copying third-party proprietary screens/assets. Create original design and assets; document licenses.
- Verify current docs and dependency resolver; no invented APIs, versions, tests or screenshots. Distinguish implemented/todo/blocked. Avoid hardcoded demo data in release.
- Commit no credentials/keystore/signing files, raw tester personal data or secrets. Ask owner for account configuration if needed; provide placeholders and secure setup guidance.
- For PRs: concise summary, scope, acceptance criteria, exact test command output, screenshots with synthetic data, migration/security impact, known limitations, rollback. Do not force-push or merge without owner workflow.

## 9. Milestones and implementation sequence
Time ranges are planning estimates for a small student team, not guarantees. Owner can re-scope P1 features explicitly, but all shipped screens must be complete and truthful.

| Milestone | Tasks | Exit gate |
|---|---|---|
| M0 Product alignment (1–2 days) | Confirm brand/package, audience, currencies, offline/auth, assets and release ownership | Scope approved; ADRs and specs committed |
| M1 Bootstrap/design system (2–3 days) | Project, SDK/pubs, theme, localization, Riverpod/GoRouter, routes, reusable widgets and navigation | Build/analyze/test; light/dark and phone/tablet examples |
| M2 Data/security foundation (3–5 days) | Encrypted local DB, secure key, schema, migrations, money/time, seed categories, repository fakes, Supabase deny-default migrations | Wrong-key/restart/migration/authorization tests pass |
| M3 Ledger & onboarding (4–6 days) | Onboarding, home, income/expense forms, history, detail/edit/delete, categories, notes/search | Critical CRUD + tests; no duplicate saves; offline persistence |
| M4 Insights/budgets/goals (4–6 days) | Query aggregates, charts and accessibility, budgets, goal entry history | Exact totals across date ranges; no double counting/actual transfers |
| M5 Quest (2–4 days) | Original art, deterministic XP/event keys, levels, achievements, hide option | Idempotent rewards, no spending incentive, visual fallback |
| M6 Settings/privacy/data management (3–5 days) | Theme, app lock, encrypted backup, CSV, validation/restore/delete, About/privacy | Secure file handling, lock, import corruption recovery, policy copy |
| M7 Hardening and QA (4–7 days) | Device, native compatibility, performance, accessibility, offline, migration, release pre-launch | Zero known blockers; approved original assets and policy package |
| M8 Internal + closed beta | Internal 2–3 days optional; closed >=14 consecutive days where rule applies | Minimum eligible testers; genuine feedback; fixes/retest evidence |
| M9 Production access/release | Submit factual answers; final review, publish approved build, support plan | Google approval required; release owner signs off |

### Branch and CI strategy
- Suggested branches `main` (protected), short-lived `feat/<module>`, `fix/<issue>`, `release/1.0.0` only if needed. PR-only to main; review at least one teammate, require analyzer and tests; squash or merge per team preference.
- CI steps: checkout vetted actions pinned to approved immutable version where feasible; setup exact tested Flutter stable; `flutter pub get`; verify lockfile; generator consistency; formatter (`dart format --output=none --set-exit-if-changed .`); `flutter analyze`; `flutter test --coverage`; migration/integration jobs; dependency/secret/license checks; build debug AAB/APK if needed; release AAB on approved tag with protected signing secrets, manual approval and artifacts.
- Store actual upload keystore in secure owner-managed location, protected backup; enable Play App Signing and retain upload key recovery process; never share passwords or keystore via repository/CI logs.
- Do not automatically publish to production until owner gives explicit approval; CI produces tested artifact and release notes. Build number monotonic, versionName user-facing. Verify actual Play policies at submission date.

## 10. Testing and validation matrix
Every check must have actual results, actual device/version, build number, date and pass/fail evidence. Use synthetic values, not users' private notes. Sample IDs map to product FRs.

| Test ID | Scenario | Expected |
|---|---|---|
| T-01 | New install no network | Onboarding completes; no login or network blocking |
| T-02 | Add income PKR 5,000 and expense PKR 350.25 | Balance 4,649.75, not float drift |
| T-03 | Amount empty/zero/negative/non-numeric/excess precision/overflow | Rejected with inline messages; no mutation |
| T-04 | Rapid double tap/save retry | One row; one eligible event |
| T-05 | Edit amount/type/date and category | Correct recomputed balance/period chart and category rules |
| T-06 | Delete transaction/cancel delete | Confirmed mutation only; dependent derived values update |
| T-07 | Unicode note, newlines, long text | Valid display/DB/search/export without log leaks |
| T-08 | Search, filter, archived category, no results | Correct rows; historical references preserved |
| T-09 | Month/year/leap day/timezone changes | Period boundaries and labels match calendar policy |
| T-10 | Empty ledger/zero chart denominator/negative recorded balance | No NaN, clear zero/negative and useful CTA |
| T-11 | Overall + category budgets; overspent | Accurate use/remaining, no double count |
| T-12 | Goal log/withdrawal, beyond goal, insufficient saved | Accurate separate goal totals, no ledger side effects |
| T-13 | XP same day retry, edit/delete/re-add | Unique award key; no XP for spend amount; consistent level |
| T-14 | Close/restart/force-stop, low network | Persistent accurate rows, no sync |
| T-15 | Migration from previous versions | Preserve rows/keys/notes; fail safely on corrupt DB |
| T-16 | Wrong/missing database key; cipher unavailable | Explicit recover/block; no plaintext fallback/reset |
| T-17 | App lock enabled/resume/cancel/unsupported | Locked when required, OS auth only, recovery explanation |
| T-18 | CSV export malicious formula-like notes | Correct escaping; explicit export only |
| T-19 | Encrypted backup/restore/corrupt/truncated/wrong passphrase/oversized | Valid restore atomic; rejects bad inputs; old state preserved |
| T-20 | Delete all with confirmation then restart | Clean local state, new key when appropriate; warning external backups remain |
| T-21 | Unauthenticated Supabase client attempts private reads/writes | Denied; no financial data transmitted |
| T-22 | Future RLS two-user tests (staging-only) | A cannot access B; spoofed owner/cross-owner FK denied |
| T-23 | TalkBack, 200% text, contrast, switch control | Names, focus order, readable labels, no clipping |
| T-24 | 320/360/390/600/840+ logical widths, portrait/landscape | Appropriate adaptive layout; no overflow |
| T-25 | Android physical low/mid/high-end + emulator, 16 KB pages | Install/launch and all native dependencies usable |
| T-26 | 10k transactions, long histories and reports | Measured profile responsiveness, stable memory; no jank blockers |
| T-27 | Permission audit & network/log scan | Least privilege, no secret or data leak; documented actual behavior |
| T-28 | Policy URL, help, store screenshots | Public link works; metadata matches actual app |
| T-29 | Upgrade signed build/data retention | Correct installed update, migration tested |
| T-30 | Full critical regression after bug fixes | All P0 journeys pass in release mode |

Additional tests: domain unit/property tests (money parser, sum, overflow, goals withdrawal, XP dates); DAO integration with in-memory and actual encrypted native DB; widget/golden light-dark, large font and error states; screen reader and physical navigation/lifecycle; profiling with Flutter DevTools; pre-launch report accessibility/security/crashes. A golden screenshot does not prove semantics or calculations.

### Bug severity and release gates
- P0 critical: data corruption/leak, incorrect money, crash/ANR blocking, inaccessible core flow, policy breach. Block release.
- P1 major: material core feature broken, serious accessibility/restore failure; block unless owner explicitly removes feature and updates metadata (never waive known security/financial defect).
- P2 moderate: non-blocking usability defect, fix/prioritize with documented workaround.
- P3 cosmetic: visual polish; record and decide.
- Release report: build hash/version, device list, test command outputs, coverage report (coverage target suggested >=80% on critical application/domain code, not proof of quality), open issues, sign-off, rollback instructions. Do not claim a percentage until measured.

## 11. Google Play preparation & release checklist
**As of 28 Dec 2026**, new personal developer accounts created after 13 Nov 2023 must satisfy >=12 testers continuously opted in for >=14 days before applying for production access; other account circumstances may differ. No publicly specified minimum daily minutes. True engagement and feedback matter. Google can require additional testing and release review is separate.

### Account and artifacts
- Appropriate personal/organization account, one-time registration fee US$25, required identity/contact/device verification, actual account circumstances confirmed. Organization requirements may include D-U-N-S; do not select false account type.
- Confirm package ID, version 1.0.0+1, signed `.aab`, Android target API >=36 (current), supported minSdk and 64-bit/16 KB native compatibility, Play App Signing and release artifact integrity.
- Store category: choose appropriate finance/personal recordkeeping category after reviewing current Play Console options. Exact display name and original icon (typically 512×512 listing), feature graphic (typically 1024×500), real device screenshots, accurate short/full text, support email/web link, country availability; verify current asset requirements.
- Store listing describes manual ledger; no claims “banking”, “financial advice”, real cash, loan, investment, guaranteed saving or encrypted storage until verified. Screenshots must be actual working release UI with synthetic data, not just concept mockups.
- Public, active, non-editable privacy policy URL, linked in-app and listing; policy explicitly describes local encryption/storage, user exports and deletion, optional SDK/config, contact, retention, no account if true; evaluate applicable privacy law with qualified counsel if needed.
- Data Safety form: audit actual SDK/network behavior. On-device-only processed data not sent off-device generally is not collected under Google's definition; if diagnostics or Supabase calls transmit user data, declare correctly. Do not select “no data collected/shared” based only on plan; verify release.
- Financial Features declaration required even for apps without such features, including closed tracks. Evaluate exact available declaration choices (“Other”, “no financial features”, incentives etc.) against shipped manual ledger/noncash XP; do not assume answer, seek official policy clarification if uncertain, disclose accurately. No banking/loans/transfers/license claims.
- Target audience and IARC content rating; if children included, comply with applicable Families policy. Do not misdeclare age. Ads declaration: no ads if none. App access: no restricted sign-in; provide instructions if app lock or restricted areas affect reviewer (review flow must work with fresh test install).
- Permissions declaration where applicable; audit release manifest (no broad/sensitive unnecessary permissions). Licenses/trademarks for all fonts/icons/character/assets.
- Pre-launch report review, crashes/ANR, security, accessibility, Android vitals, developer policy status. Review flags before submission.

### Closed beta process (app not yet public)
1. Upload signed/testable AAB to optional internal test; team fixes blockers and smoke tests.
2. Complete app setup and required declarations for closed testing. Create closed track in Play Console.
3. Recruit 18–20 real representative testers (recommended contingency, not official count). Ask permission for email list, send opt-in link, testers join on invited Google accounts and install from Play. Maintain >=12 who remain opted in continuously throughout 14-day window. A tester leaving/rejoining restarts that tester's qualifying window; avoid fabricated accounts, installs or idle minutes.
4. Start clock based on Console eligibility (not merely upload date). Keep test track active; resolve feedback, release updated build, verify dashboard status. Users can use app naturally; no fixed daily session length or guarantee approval.
5. Collect voluntary feedback via Play testing feedback or a private group/form. Do not request screenshots with real expenses or payment details. Maintain a log of tester pseudonym/consented email, join status if known, device/API, date, feature tested, bug/feedback, issue ID, fix build, retest result. Google doesn't publish a per-user scoring algorithm; never invent analytics.
6. When eligible, apply for production access. Answer questions truthfully: recruitment difficulty, real usage/features, how feedback collected and findings, target audience/value, expected install range, improvements, release readiness. Typical review within ~7 days, sometimes longer. If additional testing required, comply and fix genuine issues; no guarantee.
7. After production access, submit production release for separate policy/quality review (can take days, sometimes >=7), publish on explicit owner approval. Later review policy status, Android vitals, user feedback, security patches.

### 14-day scenario rotation (recommended, not Google requirement)
| Day | Focus | Evidence |
|---|---|---|
| 1 | Join, install, onboarding, currency | device/build, install & first-use feedback |
| 2 | Expense/income, invalid input | CRUD checks |
| 3 | Description/experience, long text | usability and Unicode notes |
| 4 | Edit/delete, duplicate tap | balance check |
| 5 | Categories, search and filters | query results |
| 6 | History and date grouping | period/date accuracy |
| 7 | Weekly/monthly report | totals vs sample rows |
| 8 | Overall/category budgets | limit/over-budget |
| 9 | Goals/contributions/withdrawals | manual separate tracking |
| 10 | Quest & XP award rules | duplicate prevention |
| 11 | Achievements, theme and accessibility | light/dark and readability |
| 12 | Offline, background/restore/app lock | lock and persistence |
| 13 | Export and encrypted restore | no sensitive data; test backup |
| 14 | Regression, feedback and fixes | issue log, tested build, readiness |

Tester daily use naturally matches personal ledger; no artificial usage duration, data collection or reviews required. Keep actual feedback summary and bug-fix records, not fabricated statements. Estimate ~3–5+ weeks after complete application, including testing and review; review duration and outcome not guaranteed.

### Production release and maintenance
- Tag release, retain source/lockfile, artifact checksum, migration version, release notes, privacy policy/Safety snapshot, sign-off, tester issue log.
- Monitor Play Console vitals/status and voluntarily reported bugs; do not enable tracking SDK without review; prioritize crashes, security, data accuracy. Publish validated hotfix with increased version code; consider staged rollout if available for updates.
- Rollback via new compatible higher version (not unsafe database downgrade), keep data migration forward-compatible; support export/recovery. No deletion of user data to resolve ordinary bugs.

## 12. Source references and package verification
Official pages checked 28 December 2026 (recheck before implementation/release):
- Flutter: [stable SDK archive](https://docs.flutter.dev/install/archive), [Android release build](https://docs.flutter.dev/deployment/android), [adaptive layouts](https://docs.flutter.dev/ui/adaptive-responsive), [localization](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization), [testing](https://docs.flutter.dev/testing).
- Drift: [encryption (sqlite3mc hook)](https://drift.simonbinder.eu/platforms/encryption/), [Drift](https://pub.dev/packages/drift), [sqlite3](https://pub.dev/packages/sqlite3), [drift_dev](https://pub.dev/packages/drift_dev), [drift_flutter](https://pub.dev/packages/drift_flutter).
- Supabase: [secure data](https://supabase.com/docs/guides/database/secure-data), [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security), [API keys](https://supabase.com/docs/guides/getting-started/api-keys), [Flutter SDK](https://pub.dev/packages/supabase_flutter).
- Runtime package candidates: [Riverpod](https://pub.dev/packages/flutter_riverpod), [GoRouter](https://pub.dev/packages/go_router), [FL Chart](https://pub.dev/packages/fl_chart), [intl](https://pub.dev/packages/intl), [uuid](https://pub.dev/packages/uuid), [path](https://pub.dev/packages/path), [path_provider](https://pub.dev/packages/path_provider), [local_auth](https://pub.dev/packages/local_auth), [secure storage](https://pub.dev/packages/flutter_secure_storage), [cryptography](https://pub.dev/packages/cryptography), [file_picker](https://pub.dev/packages/file_picker), [share_plus](https://pub.dev/packages/share_plus), [url_launcher](https://pub.dev/packages/url_launcher), [package_info_plus](https://pub.dev/packages/package_info_plus), [Rive optional](https://pub.dev/packages/rive).
- Dev packages: [flutter_lints](https://pub.dev/packages/flutter_lints), [build_runner](https://pub.dev/packages/build_runner), [mocktail](https://pub.dev/packages/mocktail), [launcher icons](https://pub.dev/packages/flutter_launcher_icons), [native splash](https://pub.dev/packages/flutter_native_splash).
- Google Play: [testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465), [closed track setup](https://support.google.com/googleplay/android-developer/answer/9845334), [app review preparation](https://support.google.com/googleplay/android-developer/answer/9859455), [financial declaration](https://support.google.com/googleplay/android-developer/answer/13849271), [Data Safety](https://support.google.com/googleplay/android-developer/answer/10787469), [target API](https://support.google.com/googleplay/android-developer/answer/11926878), [16 KB compatibility](https://developer.android.com/guide/practices/page-sizes), [functional quality](https://support.google.com/googleplay/android-developer/answer/9898783), [developer account](https://support.google.com/googleplay/android-developer/answer/6112435).

## 13. Final definition of done
- Owner-approved scope/design/brand/age audience and accurate release metadata.
- Fully functioning app, all 21 screens and supporting states, no auth or real-money services; private data stays local.
- Dependency lockfile successfully resolved, cipher/native-release tests, migration/backup/restore and all critical tests passed, actual results documented.
- No major accessibility, security, privacy or finance correctness defects; release signed and device tested.
- Accurate policy declarations and genuine closed testing (where applicable); production access and final Play review separately approved.
- No claim of deployed Supabase, running Flutter test suite, obtained developer account or Play approval until performed and verified.
