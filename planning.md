# PocketQuest — Engineering, Security, Testing & Release Plan
**Version:** 1.1 | **Date:** 28 December 2026 | **Status:** Approved plan; P0 foundation in place, features not implemented  
**Read first:** [Idea.md](Idea.md), then [design.md](design.md).  
**Stack:** Flutter + Dart, Riverpod, GoRouter, Drift/SQLite, Supabase/PostgreSQL, GitHub Actions, Android/Google Play.

## 1. Architecture decision record
- **ADR-001:** Native Flutter UI and Dart, Android first; no embedded web app, no backend business logic in widgets.
- **ADR-002:** Feature-first modular architecture with presentation/application/domain/data boundaries, simple enough for small team. Dependency direction: presentation -> application/domain interfaces; data implements domain contracts; composition root injects real adapters.
- **ADR-003:** V1 local-first and authentication-free. Drift encrypted SQLite is the authoritative financial data store. Supabase cloud schema/configuration is prepared, not personal cloud storage in this release.
- **ADR-004:** Money is integer minor units across all layers; never use double for ledger arithmetic. UUIDs for entities, explicit timestamp/date/currency semantics.
- **ADR-005:** Database migrations, RLS/security, data export and release checks are first-class deliverables; no temporary unsecured development defaults in production.
- **ADR-006:** Only essential dependencies; no Firebase Auth, Google Sign-In, ads, billing, banking APIs, SMS access, tracking or payment SDK in V1. `supabase_flutter` is not bundled in V1 because nothing calls it; the schema and access rules live in `supabase/`.
- **ADR-007:** Theme and reusable UI components from design.md. Original assets only; responsive/adaptive layout, optional gamification and accessibility.
- **ADR-009:** Mixed audience (children and adults). One private-by-default build for every age band; only the band is stored. No SDK that is not suitable for children, so no behaviour depends on the age answer being truthful.
- **ADR-010:** Login, Sign Up and Forgot Password are inert screens. No auth package, controller, network call or credential storage exists behind them.
- **ADR-011:** The V1 release build has no INTERNET permission. Links open in the user's browser. CI fails if the permission set grows.
- **ADR-012:** Keep code small: a feature starts as screen + providers + repository, and gains a layer only when a file earns the split. No interface with a single implementation; tests use the real repository on an in-memory database.
- **ADR-008:** Use app's native SQLite encryption from first schema, not plaintext migration later. Independently encrypted user backup with explicit export/restore.

## 2. Development environment and toolchain

### Install and verify
- Install Flutter stable from the [official SDK archive](https://docs.flutter.dev/install/archive); select stable build whose bundled Dart SDK meets package requirements (candidate constraints below require Dart >=3.12). **Verified and pinned: Flutter 3.44.1 / Dart 3.12.1** (Android defaults: minSdk 24, targetSdk 36, compileSdk 36, NDK 28.2.13676358). Pin the exact locally verified Flutter version in CI and developer documentation. Do not install preview toolchain just to satisfy latest packages; choose older compatible stable versions if needed.
- Android Studio + Android SDK, platform-tools, emulator/device, JDK supported by selected Gradle/AGP, Kotlin/NDK per Flutter and native dependencies; check Android API 36 platform and 16 KB page-size test environment.
- Git, GitHub, VS Code or Android Studio with Flutter/Dart extensions, Supabase CLI/dev project, Docker for local Supabase if chosen. GitHub CLI optional.
- Run:
```bash
flutter --version
dart --version
flutter doctor -v
flutter devices
flutter pub get --enforce-lockfile
```
The project already exists at the repository root with the placeholder ID `com.example.pocketquest`, which Google Play does not accept, so it cannot be published by accident. Replace **com.example** with owner-approved unique reverse-domain before initial Play upload (example com.looponics.pocketquest only if brand/domain ownership is confirmed). Package ID is not the display name and changing it after publication generally creates a different app. Do not reserve a domain or publish without approval.
- Use generated Android Gradle files; configure `compileSdk` at least target SDK and `targetSdk >=36` for current standard mobile submission. Do not blindly copy Gradle/JDK/AGP values from old tutorials; use verified stable Flutter template and dependency compatibility.
- Set `minSdk` using all selected plugin/native library requirements; suggested API 24 only if resolved packages support it. Record exact versions and tested device matrix. Android 16 KB compatibility must be verified for all bundled .so libraries.

### Proposed project structure
The repository root is the Flutter project. Folders are created when first needed.
```text
PocketQuest/                      # repository root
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
    ci.yml                        # release.yml is added in P7 with owner-held signing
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
      age_gate/                   # S22
      account/                    # S23-S25, inactive screens only
      privacy/{presentation}/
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

## 3. Dependencies
`pubspec.yaml` and `pubspec.lock` are the source of truth. Versions below were resolved together, installed and built on Flutter 3.44.1 on 28 December 2026. The first draft of this document listed sqlite3 ^3.9.4, path_provider ^2.1.7 and build_runner ^2.17.2; those cannot be installed on Flutter 3.44.1 (it pins `meta` 1.18.0 and ships Dart 3.12). Moving to a newer Flutter is a separate PR.

### Runtime packages
| Package | Locked | Why it is needed | Permission or privacy effect |
|---|---:|---|---|
| flutter_riverpod | 3.5.0 | State and dependency injection | None |
| go_router | 18.2.1 | Navigation shell, guards for age screen and app lock | None |
| drift | 2.36.0 | Typed local database, migrations, live queries | None |
| sqlite3 | 3.5.2 | Bundles SQLite3MultipleCiphers for encryption through a build hook | Native library |
| path_provider / path | 2.1.6 / 1.9.1 | App-private file locations | None |
| flutter_secure_storage | 11.2.0 | Holds the database key in Android Keystore-backed storage | None |
| local_auth | 3.0.4 | App lock with the phone's own credential | USE_BIOMETRIC |
| cryptography | 2.9.0 | Argon2id and AES-GCM for the encrypted backup file | None |
| file_picker | 13.6.3 | User picks a backup file to restore | System picker, no storage permission |
| share_plus | 13.3.1 | User saves or shares an export | System share sheet |
| url_launcher | 6.3.3 | Opens the policy and support links in the browser | None |
| package_info_plus | 10.2.2 | Version number in About | None |
| fl_chart | 1.3.2 | Donut and bar charts | None |
| uuid | 4.7.0 | Stable record IDs | None |
| intl / flutter_localizations | 0.20.2 / SDK | Text, dates and PKR, USD, GBP, EUR formatting | None |

### Development packages
| Package | Locked | Why it is needed |
|---|---:|---|
| flutter_test, integration_test | SDK | Unit, widget and on-device tests |
| flutter_lints | 6.0.0 | Static analysis rules |
| build_runner, drift_dev | 2.15.1, 2.36.0 | Drift code generation and migration checks |

### Left out on purpose
| Package | Reason |
|---|---|
| supabase_flutter | V1 makes no Supabase calls. Bundling it would add unused code and a network path to a children's-audience app. Version 2.18.6 was confirmed to resolve with this set, so adding it later is one line |
| mocktail | An in-memory database and small fakes are enough |
| flutter_launcher_icons, flutter_native_splash | Reconsider when original art exists |
| rive | Pip is drawn in Flutter code |
| Google Play Age Signals | Decide after legal advice; see section 11 |

Rules: every new package needs a row here, a changelog and advisory check, and a look at its merged-manifest effect. No `dependency_overrides`. Development commands:
```bash
flutter pub get --enforce-lockfile
dart run build_runner build
dart format .
flutter analyze --fatal-infos
flutter test
flutter test integration_test -d <device-id>
flutter build appbundle --release
```
Generated Dart files are committed. Do not run `flutter pub upgrade --major-versions` during a release.

## 4. Application bootstrap, state and navigation
1. `WidgetsFlutterBinding.ensureInitialized()`; load immutable configuration; never depend on network.
2. Resolve secure key state. If new install and database absent, create random key; if database exists but key missing/unavailable, show recovery/restore flow; **do not generate a replacement key or silently clear the database**.
3. Initialize encrypted database worker, verify cipher support and perform migrations. Failure goes to safe error UI.
4. Read local preferences, apply theme, lock status and onboarding completion.
5. If no age band is stored, or it is over 12 months old, route to the age screen (S22) before anything else except app lock.
6. Start `ProviderScope`, `MaterialApp.router`, localization and design system.
7. No Supabase client exists in V1.
8. When app lock enabled, route guard requires successful device credential before showing sensitive content. Re-check lifecycle resume according to settings; block pending deep route and avoid sensitive recent-app preview where feasible. Route guards cannot replace database security.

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
| settings | id TEXT PK; theme TEXT; locale TEXT; onboarding_done BOOL; companion_visible BOOL; app_lock_enabled BOOL; lock_on_resume BOOL; lock_timeout_seconds INT; age_band TEXT?; age_band_set_on TEXT?; updated_at_utc INTEGER | validated enums; age_band in under13/13_15/16_17/18plus; never store birth month or year; lock and age fields are excluded from backups; no cryptographic key in SQLite settings |
| categories | id TEXT PK; type TEXT; name TEXT; normalized_name TEXT; icon_key TEXT; tone_key TEXT; is_archived BOOL; created_at_utc INTEGER; updated_at_utc INTEGER | income/expense check; unique(type, normalized_name); archive to preserve FK; index(type,is_archived) |
| transactions | id TEXT PK; category_id TEXT FK; type TEXT; amount_minor INTEGER; currency_code TEXT; occurred_at_utc INTEGER; local_date TEXT; utc_offset_min INTEGER; title TEXT; note TEXT?; search_text TEXT; created_at_utc INTEGER; updated_at_utc INTEGER | search_text is title and note lowercased in Dart, because SQLite LIKE only folds ASCII; positive bounded amount; matching category type enforced by validation/DB strategy; index(local_date,occurred_at_utc,id); index(type,local_date); index(category_id,local_date) |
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

### Copy Last Month's Budget
One database transaction. Source: active budgets whose period_month is the month before the selected one. For each, match on scope and category. No match: insert with a new ID. Match: skip, or update its limit only if the user chose “Replace matching budgets”. Skip archived categories and report them. Read nothing from and write nothing to `transactions`. Running it twice gives the same result as running it once.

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
5. API keys (when a later version needs one): only publishable key (`sb_publishable_…`) can be bundled; the legacy `anon` and `service_role` keys are being deprecated by Supabase in early 2027; it is public, not a protection mechanism. Keys using elevated privileges stay server-side. Never embed DB connection password, service role or secret key in Flutter, source, `--dart-define` or APK. Secret values configured privately for CI/deploy.
6. RLS on exposed tables, explicit grants aligned with policies, deny unauthenticated access, test service role use only in trusted migration/deployment context.
7. Maintain separate migrations/test data. No real tester financial record in seeds.
8. For purely local V1, migrations and their access tests are the only Supabase deliverable; the app contains no client, URL or key. Any public config must be reviewed for actual Data Safety impact.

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
| Child gives personal information | Only an age band is stored; no contact field, account or social feature; support and external links hidden for under 13 |
| Child changes the age answer to unlock something | Nothing is unlocked by any answer; no hint is given; the screen is not offered in Settings |
| Credentials typed into inactive screens | Fields disabled, no controllers, storage or network code; tested in T-32 |
| Private data copied to a new phone without its key | Android cloud backup and device transfer are switched off in the manifest |
| Misleading money/rewards UX | Explicit “recorded balance”, manual saving & non-redeemable XP, no bank/payment UI |

### Encryption key management & backup
- Generate high-entropy key using cryptographically secure RNG on new install; save in `flutter_secure_storage` with platform-appropriate configuration. Never derive DB key from fixed app constant or device ID. Do not persist plaintext key in preferences or log it.
- Use Drift native database in background with SQLite3MultipleCiphers build hook (see pubspec). Configure documented cipher/key before database queries. Verify encryption support at runtime in **release**, not debug assert alone (the check in Drift's documentation is an assert, which release builds remove). `test/cipher_check.dart` already proves on host and Android that the file is unreadable and that a wrong or missing key fails. Guard key safely; test that wrong/no key cannot read DB and inspect artifacts for plaintext. Never fallback silently to unencrypted DB.
- Review selected cipher defaults and native package docs/implementation; test release DB, WAL/journals/temp/backups, 16 KB page-size builds; use standard library/protected storage. App-private storage and OS credential alone are not proof of encrypted database.
- Review Android automatic backup/restore rules; exclude financial database/secure-key material from OS backups where incompatible with intended design; test new install/restore/key loss. Do not promise secure erasure on flash storage.
- Portable backup: canonical typed versioned snapshot; encrypted authenticated payload using vetted library AES-GCM or equivalent AEAD and strong reviewed password-based KDF (e.g. Argon2id where supported; never below OWASP's 19 MiB, 2 iterations, 1 lane; tune upward on a real low-end phone, off the UI thread). Fresh random salt + nonce; include version/KDF parameters/encoding and validated, bounded header as authenticated metadata. Cap memory/iterations/file size on restore. Independent user passphrase, not DB key. No custom cipher. Separate approval/testing of actual chosen KDF parameters; don't hardcode unreviewed policy.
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
| mobile-ui-ux | design.md, visual reference, accessibility requirements | Original semantic mocks/components, not a visual clone; all 25 screens & states |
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

## 9. Phases
Each phase ends with a PR. Every gate also requires green CI and, for UI work, screenshots with synthetic data.

| Phase | Depends on | Deliverables | Exit gate |
|---|---|---|---|
| **P0 Foundation** | Approved plan | Updated specs, Flutter project, verified dependencies, CI, branch protection | All CI checks pass on the P0 pull request |
| **P1 Design system** | P0, final name and package ID | Theme, tokens, bundled font, localization, router shell, shared widgets | Shell passes at 320, 390, 600 and 840 widths, light and dark, 200% text (T-23, T-24) |
| **P2 Data and security** | P1 | Money parser for 4 currencies, calendar rules, encrypted database, key service, seeds, Supabase deny-all migration | T-02, T-03, T-09, T-15, T-16, T-21, T-34 |
| **P3 Ledger** | P2 | S22 age screen, S01–S10, inactive S23–S25, basic settings | T-01, T-04 to T-08, T-10, T-14, T-31, T-32 on a device in airplane mode |
| **P4 Insights, budgets, goals** | P3 | S11–S15, Copy Last Month's Budget | T-09 to T-12, T-33; chart totals equal ledger totals for the same filter |
| **P5 Quest** | P3 | S16, S17, Pip, XP, achievements, outfits | T-13; owner approves Pip artwork |
| **P6 Settings, data, lock** | P3–P5 | S18–S21, CSV, encrypted backup and restore, delete all, app lock | T-17 to T-20 |
| **P7 Hardening** | P1–P6 | Security review, accessibility audit, 10,000-record profiling, signed release, policy drafts | T-22 to T-30, T-35; no open P0/P1 defects |
| **P8 Closed test** | P7, Play account | Upload, declarations, tester log | Testing rule in section 11 met |
| **P9 Production** | P8 | Listing, production access, tagged release | Google approval and explicit owner go-ahead |

### Branch and CI strategy
- `main` is protected: PR required, all required checks green and up to date, conversations resolved, no force-push or deletion, and the rules apply to administrators too.
- Auto-merge is enabled on the repository and is opt-in per PR. Only people with write access can turn it on or merge, and it waits for every required check. While the owner is the only collaborator, turning it on is the approval, because GitHub does not let authors approve their own PR and requiring a review would block every PR. **When a second trusted reviewer joins, set required approvals to 1.**
- PRs from forks run with a read-only token and no secrets. `pull_request_target` is not used.
- `.github/workflows/ci.yml` runs four required jobs in parallel, with every action pinned to a commit:

| Job | Checks |
|---|---|
| quality | Lockfile unchanged, formatting, static analysis, unit and widget tests with coverage |
| integration | Integration tests on an Android 16 (API 36) emulator |
| security | Secret scan of the full history, known-vulnerability scan of `pubspec.lock` |
| android-release | Release app bundle and APK, target SDK, permission allow-list, 16 KB alignment |

- Release signing is not in CI. P7 adds it with owner-held secrets and manual approval.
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
| T-31 | Age screen: empty, future, band edges, 12-month repeat, Back | Neutral wording; correct band; month and year absent from database, logs and backup |
| T-32 | Tap, paste and autofill on S23–S25 | No text accepted, stored or sent; notice read first by TalkBack |
| T-33 | Copy budgets: empty month, partial overlap, keep, replace, cancel, run twice, archived category, December to January | Transactions unchanged; nothing overwritten without confirmation; atomic |
| T-34 | PKR, USD, GBP, EUR parsing and display | 2 decimals, correct label, no conversion |
| T-35 | Families audit of the release build | No advertising ID, analytics, location or INTERNET permission; SDK list reviewed |

Additional tests: domain unit/property tests (money parser, sum, overflow, goals withdrawal, XP dates); DAO integration with in-memory and actual encrypted native DB; widget/golden light-dark, large font and error states; screen reader and physical navigation/lifecycle; profiling with Flutter DevTools; pre-launch report accessibility/security/crashes. A golden screenshot does not prove semantics or calculations.

### Bug severity and release gates
- P0 critical: data corruption/leak, incorrect money, crash/ANR blocking, inaccessible core flow, policy breach. Block release.
- P1 major: material core feature broken, serious accessibility/restore failure; block unless owner explicitly removes feature and updates metadata (never waive known security/financial defect).
- P2 moderate: non-blocking usability defect, fix/prioritize with documented workaround.
- P3 cosmetic: visual polish; record and decide.
- Release report: build hash/version, device list, test command outputs, coverage report (coverage target suggested >=80% on critical application/domain code, not proof of quality), open issues, sign-off, rollback instructions. Do not claim a percentage until measured.

## 11. Google Play preparation & release checklist
**As of 28 Dec 2026**, new apps must target API 36 (met), and Play Console warns that updates must support 16 KB memory pages by 1 February 2027. Also, new personal developer accounts created after 13 Nov 2023 must satisfy >=12 testers continuously opted in for >=14 days before applying for production access; other account circumstances may differ. No publicly specified minimum daily minutes. True engagement and feedback matter. Google can require additional testing and release review is separate.

### Account and artifacts
- Appropriate personal/organization account, one-time registration fee US$25, required identity/contact/device verification, actual account circumstances confirmed. Organization requirements may include D-U-N-S; do not select false account type.
- Confirm package ID, version 1.0.0+1, signed `.aab`, Android target API >=36 (current), supported minSdk and 64-bit/16 KB native compatibility, Play App Signing and release artifact integrity.
- Store category: choose appropriate finance/personal recordkeeping category after reviewing current Play Console options. Exact display name and original icon (typically 512×512 listing), feature graphic (typically 1024×500), real device screenshots, accurate short/full text, support email/web link, country availability; verify current asset requirements.
- Store listing describes manual ledger; no claims “banking”, “financial advice”, real cash, loan, investment, guaranteed saving or encrypted storage until verified. Screenshots must be actual working release UI with synthetic data, not just concept mockups.
- Public, active, non-editable privacy policy URL, linked in-app and listing; policy explicitly describes local encryption/storage, user exports and deletion, optional SDK/config, contact, retention, no account if true; evaluate applicable privacy law with qualified counsel if needed.
- Data Safety form: audit actual SDK/network behavior. On-device-only processed data not sent off-device generally is not collected under Google's definition; if diagnostics or Supabase calls transmit user data, declare correctly. Do not select “no data collected/shared” based only on plan; verify release.
- Financial Features declaration required even for apps without such features, including closed tracks. Evaluate exact available declaration choices (“Other”, “no financial features”, incentives etc.) against shipped manual ledger/noncash XP; do not assume answer, seek official policy clarification if uncertain, disclose accurately. No banking/loans/transfers/license claims.
- Target audience and IARC content rating: the audience includes under-18s, so Families policy applies. Required and planned: accurate age groups, content suitable for children, neutral age screen, no AAID or device identifiers sent, only SDKs suitable for children, disclosed data practices, COPPA and GDPR compliance. Google may review the declared audience against the app's look, so listing art must match it. Do not misdeclare age.
- US state app-store age laws (Texas in effect; others dated 2027 in the sources checked): Google offers the Play Age Signals API (beta) but does not require it, and leaves the legal duty with the developer. Get legal advice before launching in the US; excluding affected regions at first is an option.
- Inactive account screens: Play rejects limited or broken functionality. The notice text reduces the risk; hiding the Settings row for the store release removes it. Ads declaration: no ads if none. App access: no restricted sign-in; provide instructions if app lock or restricted areas affect reviewer (review flow must work with fresh test install).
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
- Audience: [Families policies](https://support.google.com/googleplay/android-developer/answer/9893335), [target audience and age screen](https://support.google.com/googleplay/android-developer/answer/9867159), [US state age laws](https://support.google.com/googleplay/android-developer/answer/16569691), [FTC COPPA FAQ](https://www.ftc.gov/business-guidance/resources/complying-coppa-frequently-asked-questions).
- Google Play: [testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465), [closed track setup](https://support.google.com/googleplay/android-developer/answer/9845334), [app review preparation](https://support.google.com/googleplay/android-developer/answer/9859455), [financial declaration](https://support.google.com/googleplay/android-developer/answer/13849271), [Data Safety](https://support.google.com/googleplay/android-developer/answer/10787469), [target API](https://support.google.com/googleplay/android-developer/answer/11926878), [16 KB compatibility](https://developer.android.com/guide/practices/page-sizes), [functional quality](https://support.google.com/googleplay/android-developer/answer/9898783), [developer account](https://support.google.com/googleplay/android-developer/answer/6112435).

## 13. Final definition of done
- Owner-approved scope/design/brand/age audience and accurate release metadata.
- Fully functioning app, all 25 screens and supporting states, no auth or real-money services; private data stays local.
- Dependency lockfile successfully resolved, cipher/native-release tests, migration/backup/restore and all critical tests passed, actual results documented.
- No major accessibility, security, privacy or finance correctness defects; release signed and device tested.
- Accurate policy declarations and genuine closed testing (where applicable); production access and final Play review separately approved.
- No claim of deployed Supabase, running Flutter test suite, obtained developer account or Play approval until performed and verified.
