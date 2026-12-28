# PocketQuest — Product Idea & Requirements
**Version:** 1.1 specification | **Status:** Updated to the approved plan; feature work awaits owner approval | **Date:** 28 December 2026  
**Platform:** Android first (Google Play); Flutter architecture permits later iOS support.  
**Companion documents:** [planning.md](planning.md) (engineering/release), [design.md](design.md) (UI/UX).  
**Naming:** PocketQuest and the companion name Pip are working names; verify brand/trademark and Play listing availability before release. No current name ownership is claimed. **Known conflict (28 Dec 2026):** "PocketQuest: Kids Chore Chart" (com.loming.pocketquest), a pocket-money quest app, is already on Google Play. The owner must confirm or change the name before a package ID is registered.

## 1. Product vision
PocketQuest is a privacy-first, offline-capable, gamified personal income and expense journal (digital hisab khata) built for students and young adults. It helps people remember what they spent, record cash or pocket money, write a description and personal experience, see spending patterns, plan manually tracked budgets and savings targets, and build a consistent recording habit.

**Promise:** Track money, not move money. The app is a recordkeeping tool; it does not hold funds, connect to financial accounts, provide personalized financial recommendations, or perform regulated services.

Example: A student receives PKR 5,000, records PKR 350 for lunch, adds the note “Tried the new campus café with friends,” and later sees food spending on a monthly chart. The user may receive cosmetic XP for completing a recording habit. No money is sent anywhere.

## 2. Product principles
1. **Utility first.** Ledger and clear totals remain the main value; gamification is a secondary, optional layer.
2. **Fast entry.** Reach the amount/category/description form with one primary action; optimize common entry to a few taps and short typing.
3. **Privacy by default.** No login requirement, no bank permissions, no tracking SDK in the initial release. Financial notes can be sensitive; keep them on-device.
4. **Offline reliability.** All core workflows work in airplane mode, after process death, and after relaunch.
5. **Accuracy.** Money is integer minor units, not floating point. Totals, filters and charts use exactly the same sources and time periods.
6. **Healthy interaction.** XP rewards logging/review habits, not spending more, paying, or gambling. No streak punishment, cash prizes, pressure, or misleading financial claims.
7. **Scalability.** Feature-first Flutter code, repository interfaces, typed data, tested migration path, Supabase-compatible cloud schema later.
8. **Accessibility.** Readable text, accessible chart summaries, screen-reader controls, color-independent status, responsive layout, reduced-motion support.
9. **Honesty.** User-facing copy and Play Store declarations reflect features actually shipped, not planned functionality.

## 3. Target audience and user personas
- University/college students managing pocket money, cash and recurring expenses.
- Young adults who want simple personal expense tracking without bank integration or mandatory sign-in.
- Any adult who wants a private, manual ledger and budget overview.

**Audience decision (approved 28 December 2026):** PocketQuest is for people aged 15 and over, in all countries. The app keeps the safeguards planned for younger users: no ads, tracking, accounts or internet permission. Consequences:
- A neutral age screen runs on first launch. It asks for month and year of birth with nothing preselected, never says an age is required, and never hints that an answer unlocks anything.
- Only whether someone is 15 or over, and the date they answered, are stored on the device. The birth month and year are discarded immediately. Someone under 15 sees a neutral stop screen and is asked again after 12 months; no one else is asked twice.
- The same private-by-default app is given to everyone: no ads, tracking, analytics, advertising ID, location, social features or account. Nobody is blocked because of age.
- Support opens the public GitHub issues page, with a warning not to include financial details. The full privacy text stays readable in the app.
- Under 18: future accounts stay unavailable until a parental-consent design is approved and legally reviewed.
- The exact age groups ticked in Play Console are an owner declaration. Google says to choose both adults and children only if the app is truly designed for them, and applies local law to decide who is a child.

### Core user journeys
| Persona | Need | Outcome |
|---|---|---|
| Campus commuter | Track daily transport/canteen purchases | Quick, searchable expenses with notes |
| Allowance recipient | Record incoming cash and spending | Accurate recorded balance |
| Goal planner | Monitor money manually set aside | Progress toward a goal, without any transfer |
| Privacy-sensitive user | Avoid cloud accounts | On-device ledger and optional app lock |
| Habit builder | Remember to record transactions | Optional virtual XP and milestones |

## 4. V1 scope and release boundary

| Capability | V1 | Details |
|---|---|---|
| Neutral age screen | Yes | First launch, stores only an age band on the device |
| Local onboarding | Yes | Skip optional name/starting balance, select ledger currency (PKR, USD, GBP or EUR) |
| Manual expense & income | Yes | Add, view, edit, delete; amount, category, date/time, description and optional note |
| Personal experience/description | Yes | Free-text journal-style note attached to a transaction; no public social feed |
| Custom categories | Yes | Defaults + create/edit/archive; preserve references |
| Transaction history | Yes | Date grouping, search, category/type/date filters, pagination |
| Recorded balance | Yes | Opening balance + all recorded income − all recorded expenses |
| Analytics | Yes | Week/month/year and custom dates if validated; totals, category share, time series |
| Manual budgets | Yes | Monthly overall/category spending limits; progress and remaining amount; Copy Last Month's Budget |
| Savings goals | Yes | Manually record contributions/withdrawals; separate tracking ledger, not a payment |
| Virtual companion | Yes | Original Pip design; basic cosmetic states, optional hide |
| XP and achievements | Yes | Non-redeemable, local-only, no monetary value |
| Light/dark/system theme | Yes | Same design tokens and semantic contrast |
| Export/backup/restore | Yes | CSV export plus encrypted portable backup; validate restore and require confirmation |
| App lock | Yes | Optional OS-supported biometric/device credential, if device supports it |
| Privacy policy / About | Yes | Public policy link and in-app accessible explanation; support contact |
| Local data deletion | Yes | Confirm, clear local records, reset dependent state and secure keys appropriately |
| Supabase project & repository contract | Yes | Backend preparation, migrations and RLS tests; no private record uploads without real authentication |
| Public Supabase config/catalog | Optional | Only read-only non-sensitive published content; disabled by default unless deliberately approved |
| Login, Sign Up, Forgot Password screens | Yes, inactive | Built and reachable from Settings only. Fields and buttons are disabled, nothing can be typed or stored, and a notice says accounts are not available in this version |
| Supabase Auth, Google Sign-In | No | Actual authentication is disabled in V1 per product decision |
| Cloud personal data / device synchronization | No | Future only with authenticated user isolation, consent and policy update |
| Subscriptions, ads, premium plans | No | No billing SDK or paywall in V1 |
| Real money rewards, payment, transfer, cash-out | No | Explicitly excluded |
| Banking, lending, credit, investment/trading, crypto | No | Explicitly excluded |
| Bank/SMS scraping, contact import, location tracking | No | No associated permissions |
| Automatic conversion or exchange-rate service | No | One ledger currency, no exchange-rate assumptions |

### Scope rationale: Flutter + Dart + Supabase
Flutter and Dart implement the actual application. Supabase is the planned database and backend and will have versioned schema and access-policy preparation from the beginning. Since Google Sign-In and all Supabase Auth are off in V1, the secure design must **not silently upload private financial data to unauthenticated Supabase tables**. A publishable key or locally generated device UUID is not a user identity or a security boundary. V1's local data source is Drift/SQLite with encryption and a secure key. If the owner later requires cloud sync in V1, obtain approval to change scope and implement a real authenticated identity and tested RLS first.

## 5. Functional requirements & acceptance criteria
Priority key: **P0** launch blocker; **P1** required for planned V1, may be re-scoped only by explicit owner approval. All user-visible routes must work; no placeholder buttons.

| ID | Priority | Requirement | Acceptance test |
|---|---|---|---|
| FR-01 | P0 | First launch | New install opens the neutral age screen (FR-31), then local onboarding; it can be skipped except choosing/confirming currency; no account prompt or network dependency. |
| FR-02 | P0 | Local profile | Display name optional; initial value defaults to zero; edit name/appearance later; no unnecessary personal details. |
| FR-03 | P0 | Currency | PKR (default), USD, GBP or EUR, all with 2 decimal places; choose before first monetary entry; preserve currency code and minor-unit precision. Changing an existing ledger currency is blocked rather than falsely converting. |
| FR-04 | P0 | Create expense | Positive valid amount + active expense category; optional text/date; persisted atomically; balance is updated once; not duplicated on repeated tap. |
| FR-05 | P0 | Create income | Same reliable entry flow with income category; income affects recorded balance positively. |
| FR-06 | P0 | View ledger | Sorted by transaction occurrence date/time, then stable ID; grouped by local date; types visibly distinct. |
| FR-07 | P0 | Edit and delete | Edit amount/date/category/description/note; recalculate all affected totals; confirm deletion or undo safely; no stale analytics. |
| FR-08 | P1 | Search / filters | Case-insensitive (including non-English letters) description, note and category search; by type/date/category; filters have clear reset; empty results clearly explained. |
| FR-09 | P0 | Categories | Seed useful defaults; custom name and icon; duplicate names disallowed per type; if an archived category holds the name, offer to restore it; archive rather than delete referenced categories. |
| FR-10 | P0 | Balance | Opening balance + all income − all expenses; show negative value without truncation; label recorded, not bank balance. |
| FR-11 | P0 | Analytics totals | Period income/expense/net; category totals and trend computed from same filtered rows, with explicit period label and denominator. |
| FR-12 | P1 | Charts | Donut for category shares, bars for time series; tap/focus labels, accessible equivalent list, no-data state. |
| FR-13 | P1 | Budgets | Create/edit/archive one monthly overall budget and optional category budgets; expense-only usage; show remaining/over-limit and period. |
| FR-14 | P1 | Savings goals | Name, target, optional date, manual contributions and withdrawals; no automatic debits or transfers; prevent negative saved amount. |
| FR-15 | P1 | Companion | Original local-only character with level/progress/outfit unlocks; hideable; never obstructs core actions. |
| FR-16 | P1 | XP | Award once per eligible action period using idempotent events; not based on amount or money spent. No real value, redeem, exchange, purchases or transfers. |
| FR-17 | P1 | Achievements | Clearly distinguish locked and earned milestones; explain how to earn; no cash. |
| FR-18 | P0 | Persistence | Records and preferences survive app restart, offline, app updates and tested schema migrations. |
| FR-19 | P1 | App lock | Optional; use OS auth; cancellation remains locked; unsupported device gets explanation and safe fallback settings. |
| FR-20 | P0 | Export | User-initiated CSV; warn it is readable; sanitize formula-like text; allow OS share/save without broad storage permissions. |
| FR-21 | P0 | Portable backup | Versioned encrypted backup file with user-chosen passphrase, integrity checked; test correct/incorrect passphrase and corruption. No plaintext secrets exported. |
| FR-22 | P0 | Restore | Validate format/version/size/foreign keys and balances; preview summary; replace only after explicit confirmation; transaction rollback on error. |
| FR-23 | P0 | Delete data | Clear local records, goals, preferences, XP and keys where appropriate; explain external copies/backups remain user's responsibility. |
| FR-24 | P0 | Privacy/About | Policy is available in-app and through public working URL; explain local storage, no transfer, no cash rewards, data lifecycle, support. |
| FR-25 | P0 | Theme/adaptivity | Light/dark/system honor preferences; phone/tablet layout; keyboard and screen-reader support; no clipping at large fonts. |
| FR-26 | P0 | Failure handling | Invalid amount, storage full, unavailable file, auth cancellation, database unlock/migration failure get user-actionable messages; never silently lose money records. |
| FR-27 | P0 | Offline | Install/open after app acquired, add/edit/delete, analytics, budgets and XP without network; network unavailable does not block UI. |
| FR-28 | P0 | No financial services | No UI/action implying bank balance, payout, loan, interest, investment advice or real money rewards. |
| FR-29 | P0 | Cloud isolation | Private cloud operations disabled; future-only schema is deny-by-default; no service keys, no remote personal data. |
| FR-30 | P0 | Store accuracy | Listing descriptions, screenshots, declarations and policy accurately match release build and dependencies. |
| FR-31 | P0 | Neutral age screen | First launch asks month and year of birth, with no default, no age hint and no encouragement to change the answer; invalid or future dates are rejected; only the 15-or-over result and set date persist; no network call. Under 15 stops at a neutral screen. |
| FR-32 | P1 | Inactive account screens | Login, Sign Up and Forgot Password exist, reachable only from Settings; every field and submit control is disabled and announced as unavailable; no text can be entered, stored, logged or sent; the app never claims a sign-in, account or reset email. |
| FR-33 | P1 | Copy Last Month's Budget | Copies active overall and category limits from the previous month into the selected month; creates no transactions and copies no spending; existing budgets are kept unless the user confirms replacing them; archived categories are skipped and named; the whole copy is one atomic step. |
| FR-34 | P0 | Families safeguards | No advertising ID, ads, analytics, location, phone identifiers or unapproved SDKs in the release build; checked on the merged manifest in CI. |

## 6. Data and business rules
### Money and currency
- Store positive transaction amounts as signed 64-bit integer minor units with separate income/expense type; choose a checked maximum and reject overflow. For PKR, 350.25 is 35025 paisa. Parse decimals without binary floating-point multiplication and reject unsupported fractional precision. Use ISO 4217 code/precision mapping from a verified source.
- One ledger currency for V1: PKR (default), USD, GBP or EUR. Each uses 2 decimal places. Always show the code or an unambiguous symbol (PKR, US$, £, €). No silent FX, mixed-currency sum or symbols without currency label.
- Starting balance may be zero or signed; store in minor units, with explicit date/initial ledger metadata. It is not a spend/income transaction. It can be edited later in the local profile, after a warning that the recorded balance will change.
- All aggregates must be consistent with the same active (not deleted) rows. Time filters use local calendar dates, timezone-aware resolution, inclusive start and exclusive next period end. Store occurrence UTC timestamp and the recorded local calendar date/timezone offset; design a documented policy for historical day grouping when locale changes.
- Display income/expense using type label + sign/icon, not color only. A negative recorded balance is valid.
- Recorded balance is not available bank funds. Avoid “account connected”, “cash available”, “send”, “withdraw cash”, or “transfer now” labels.

### Income/expense notes
- Required fields: type, amount, category and date. Description title is recommended; allow safe default category name if blank (show generated label, not fabricated note). Notes optional, multiline, local. Proposed max title 120 Unicode characters and note 2,000 characters; test Unicode/emoji/newline.
- Prevent invalid values and duplicate submissions. Offer confirmation when leaving a modified form.
- No file/photo attachments in V1; no camera/gallery/contact/SMS access necessary.

### Categories
- Default expense categories: Food & dining, Transport, Education, Shopping, Bills, Entertainment, Health, Other.
- Default income categories: Pocket money, Salary, Freelance, Gift, Refund, Other. “Refund” is explicitly an income record for V1; not a hidden reversal.
- Names are unique per type after trim and normalized comparison; icon and semantic tint chosen from approved list, no arbitrary download. Active/archived status; archived category remains visible in past records and reports.
- A category's type (income/expense) is fixed once created. A transaction may change type while being edited; that clears its category and requires a new choice. Reassign safely before archive only if user requests.

### Budgets
- Monthly overall target and at most one budget per category per month. Overall budget is not the sum of category budgets unless user specifically allocates; overlapping numbers must not be added twice.
- Used = sum of expense rows in that budget's period/category; remaining = limit minus used; do not clamp negative remainder. Progress bar may visually cap at 100%, accompanied by the true numeric percentage and “over by Rs X.” No financial advice.
- **Copy Last Month's Budget:** copies limits only, for the active overall and category budgets of the previous calendar month. If the selected month already has budgets, the user sees how many match and chooses “Keep mine and add the missing ones” (default), “Replace matching budgets” or Cancel. Transactions, spending and other months are never touched. If last month has no budgets, the button is disabled with the reason shown.

### Savings
- Goal saved amount = contributions − withdrawals logged separately. Target amount > 0, saved amount >= 0, target date optional. Progress can exceed 100%; show actual saved amount. Goals never change recorded balance automatically. If user records a real expense, they do that separately in Ledger.
- Labels: “Log savings”, “Record withdrawal”, “Saved toward goal”; explain manual tracking only. No payment rails, subscriptions or bank connection.

### XP and milestones
- Proposed deterministic V1 rules (configurable constants, local): first successfully recorded transaction per local day +10 XP; first meaningful weekly Insights review +20 XP; no extra XP for larger amounts, repeating saves, or deleting/re-adding an entry the same day. The daily key uses the day the record was created, not the date typed on it, so backdating earns nothing extra. A weekly Insights review counts when Insights is opened for an ISO week that contains at least one record. Record a unique award key such as `daily-record:2026-12-28` or `weekly-review:2026-W53` using local calendar policy.
- Level thresholds proposal: 0, 100, 250, 500, 850, 1,300, 1,900, 2,600; show next level, no random loot boxes. Persist XP history and achievement keys. Cosmetic rewards only; cannot buy, redeem, trade, or transfer them.
- Achievements examples: first entry, 3 recording days, 7 recording days, 30 recording days, first income, first expense, custom category, first Insights review, three weekly reviews, first budget, first goal, logged progress on a goal four times. Cosmetic outfits for Pip unlock at levels 2, 4, 6 and 8. Avoid requiring spending to unlock; reward documentation habits rather than financial outcomes. Removing a record should update balances immediately; preserve already-earned cosmetic XP audit event to avoid reward loops. Define rule variants in code, test and version them.
- Do not penalize missed days; display active record days and gentle encouragement. No leaderboards or public social data.

### Privacy and data lifecycle
- No automatic crash telemetry/user analytics unless owner explicitly approves and revises privacy/Data Safety. Financial analytics on device is not third-party usage analytics.
- Keep records in app-private directory, encrypt database, store generated encryption key in platform secure storage. App lock is additional access control, not a replacement for encryption.
- Export and backup are explicit. Warn CSV is unencrypted and external copies survive app deletion. Encrypted backup has its own passphrase, never exports internal key.
- No account deletion system is necessary while truly no user accounts are created, but a local delete-all action is mandatory by product design. Reassess Google's account deletion requirements when introducing accounts.

## 7. Non-functional requirements
Targets below are engineering acceptance goals, not guaranteed achieved metrics; measure on physical release devices.
- Stability: zero known P0/P1 user-blocking or data-corrupting defects at release; no crash/ANR on tested critical journeys.
- Performance: target cold start under 2s on reference mid-range Android phone; target transaction save <300ms for a typical local dataset; pagination and background database work; measure in profile/release mode including a 10,000-record dataset.
- Security: deny unauthenticated remote writes, no secrets in APK/logs/repo, authenticated encryption, least privilege, backup validation, input bounds and safe SQL/CSV handling; threat model and release tests in planning.md.
- Reliability: transaction atomicity, tested migrations, restore rollback, valid totals after edits/deletions and restart.
- Accessibility: >=48 dp interactive targets as default mobile goal, semantic labels, scalable text, keyboard focus, chart list alternatives, support reduced motion, test light/dark contrast.
- Localization: English initial UI; externalize strings and locale-sensitive number/date format, PKR first; future Urdu translation/RTL only after linguistic review.
- Compatibility: Android-first, target API >=36 as of 28 Dec 2026; choose minimum SDK from actual Flutter/plugin requirements, test low-memory devices, 16 KB pages, current devices and tablets. Recheck policies before submission.
- Offline: core functions continue without internet. External policy URL may need connectivity; include an in-app readable summary or bundled current policy.
- Maintainability: typed immutable models, feature boundaries, repository abstractions, deterministic test fixtures, CI gates, reviewed dependencies and migrations.
- Privacy: no personal notes in logs, builds, screenshots, feedback, telemetry, public Supabase or shared sample datasets.

## 8. Success measures (privacy-preserving)
- 100% critical test scenarios pass on target devices before submission.
- At least 12 continuously opted-in testers for 14 consecutive days when new personal-account rule applies; recruit 18–20 genuine testers as a contingency.
- Collect qualitative notes: entry ease, accuracy trust, readability, usefulness of reports, any confusion about real money, offline behavior and accessibility.
- Record issue -> fix -> retest; do not fabricate engagement or collect personal finance records to prove testing.
- Future analytics only after explicit design and privacy review; no tracking by default.
- Target adoption: active user can record typical expense rapidly; verify with usability sessions rather than claiming a specific engagement rate.

## 9. Future roadmap (separate approval)
- Authenticated Supabase cloud backup/sync with consent, per-user RLS, conflict resolution and deletion controls.
- Multi-device account recovery, optional Google Sign-In and email authentication (no automatic upload on first launch).
- Multi-currency ledgers with explicit per-currency reports and clearly sourced conversion if ever added.
- Optional notification reminders, receipt attachments with permission review, Urdu/RTL localization, iOS release, additional accessibility improvements.
- Premium cosmetic features/subscriptions only after billing/policy review; never real cash rewards, transfers, loans, or investments in the planned product direction.

## 10. Open decisions and ownership
- **Decided:** ages 15 and over; all countries; package ID `io.github.akifnaveed12.pocketquest`; slogan “Make every coin count”; currencies PKR, USD, GBP, EUR; Copy Last Month's Budget; inactive account screens stay visible; public repository; English at launch; support through GitHub issues; privacy policy in PRIVACY.md.
- **Still open:** Google Play listing name (the name conflict above), personal or company Play Console account, and the support email Google Play shows on the listing.
- **Needs legal advice:** children's privacy law in the launch countries (COPPA, GDPR and local rules), and whether US state app-store age laws require this app to read Google's Play Age Signals. Google does not mandate that API but says developers must work out their own obligations.
- Confirm that inactive account screens should stay visible in the store release. They add no function and a reviewer may read them as unfinished; hiding them is one line.
- Confirm whether separate experience journal (not tied to a transaction) is wanted; current V1 notes attach to the expense/income entry.
- Confirm optional public Supabase read-only content need. No private cloud data until authentication.
- Confirm Android minimum supported versions based on selected package solver and physical device availability; proposed baseline API 24 only if dependencies support it.
- Confirm approved original icon/mascot art, font license, and store listing assets. No copying third-party reference screens.
- Confirm all policy-sensitive changes before launch. This plan is a specification, not a deployed app or a guarantee of Google Play approval.

## 11. Source of policy truth (checked 28 December 2026)
- [Google Play testing requirements for new personal developer accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Google Play app content and review preparations](https://support.google.com/googleplay/android-developer/answer/9859455)
- [Google Play financial features declaration](https://support.google.com/googleplay/android-developer/answer/13849271)
- [Google Play Families policies](https://support.google.com/googleplay/android-developer/answer/9893335)
- [Target audience and neutral age screen](https://support.google.com/googleplay/android-developer/answer/9867159)
- [FTC COPPA FAQ](https://www.ftc.gov/business-guidance/resources/complying-coppa-frequently-asked-questions)
- [Google Play and US state age laws](https://support.google.com/googleplay/android-developer/answer/16569691)
- [Google Play Data Safety](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Google Play target API](https://support.google.com/googleplay/android-developer/answer/11926878)
- [Google Play functionality / content / UX](https://support.google.com/googleplay/android-developer/answer/9898783)
- [Supabase secure data](https://supabase.com/docs/guides/database/secure-data)
- [Flutter adaptive and responsive design](https://docs.flutter.dev/ui/adaptive-responsive)

**Document rule:** Implement Idea.md's required scope, planning.md's technical architecture and release gates, and design.md's UI spec together. Changes to money rules, privacy, cloud/auth or policy require owner review.
