# PocketQuest — Complete UI/UX & Design System
**Version:** 1.1 | **Date:** 28 December 2026 | **Status:** Updated to the approved plan  
**Related:** [Idea.md](Idea.md) (scope/rules), [planning.md](planning.md) (architecture, pubspec, security, release).  
**Target:** Android-first; adaptive phone/tablet, portrait/landscape, accessible light/dark/system theme. 25 primary screen concepts plus modal and operational states. All example data is synthetic.

## 1. Creative direction
### Brand
PocketQuest — *Make every rupee count.* A polished private money journal: clean and calm like a premium finance app, warm and motivating like a habit tracker. It should not look like a banking app, game of chance, or a childish toy.

The supplied reference image shows three white mobile screens with a lavender gradient balance area, modular summary cards, a multicolored donut report, goal-progress cards and a prominent add control. Use these **general visual principles**: clear hierarchy, generous whitespace, high-contrast numeric typography, rounded cards, pastel category accents and visual analytics. Do **not** recreate the reference's exact screen layout, iconography, typography, branding, artwork, wording or card arrangement. PocketQuest has its own hierarchy, navigation, data model and original character.

### Mood and differentiation
- Warm lavender/purple as brand accent; deep plum hero card, pale violet surfaces and mint/amber accents.
- Minimal, editorial typographic hierarchy: balance and amount stand out; secondary labels remain quiet but legible.
- Distinct five-position navigation: Home, Ledger, Add action, Insights, Quest. Goals and budgets live within Insights; settings via top-right button.
- Original Pip mascot: a rounded lilac seed-like companion with a small mint sprout, friendly face, tiny feet. Cosmetic only. No copied characters, real currency imagery or bank-brand look. Keep character small on financial screens, prominent only on Quest.
- No clutter, unrelated badges, invented recommendations, dark patterns, ad-like CTAs, unnecessary gradients or decorative glass blur. Core controls must be fast to use.

### Product copy
- Use simple English, short action verbs: Add expense, Save transaction, Edit, Log savings, View ledger, Export CSV, Backup, Restore.
- “Recorded balance,” not bank balance; “Savings progress,” not held money; “Virtual XP has no cash value.”
- No guarantee to save money, no personalized financial advice, no “cash out” or payout language.
- Tone friendly, neutral, non-judgmental. No shaming for spending or missed streaks.
- Default PKR in examples; currency chosen on setup. Actual display uses locale/currency rules; no fixed Rs label if selected currency differs.

## 2. Color system
Use semantic roles, not raw colors scattered across widgets. The following is a candidate palette; verify contrast on actual widgets and system text sizes before release.

| Token | Light | Dark | Usage |
|---|---|---|---|
| primary | #5747CF | #B6AAFF | Main actions, selected tabs, brand |
| onPrimary | #FFFFFF | #211D32 | Text/icons on primary |
| primaryContainer | #EAE7FC | #32285C | Soft selected chip, quest surface |
| onPrimaryContainer | #392A99 | #E4DEFF | Content within soft surface |
| background | #F5F5F9 | #151322 | Page canvas |
| surface | #FFFFFF | #211E31 | Main cards, forms, nav |
| surfaceAlt | #F0EDF8 | #2C273D | Grouped field background |
| onSurface | #211D32 | #F6F3FC | Main readable content |
| onSurfaceVariant | #6B647B | #BBB4CE | Secondary labels |
| outline | #E6E2EE | #362F48 | Dividers/card borders (not only focus signal) |
| focus | #5747CF | #B6AAFF | Visible focus/selected state |
| brandHeroStart | #29205D | #251C53 | Hero gradient start |
| brandHeroEnd | #5544D0 | #4C3C9C | Hero gradient end |
| onHero | #FFFFFF | #FFFFFF | Balance, figures, labels |
| income | #08755F | #7FE0BC | Positive income; also + sign/icon |
| incomeContainer | #DDF4EC | #1D4239 | Income background |
| expense | #B43B56 | #FFA8B8 | Expense/negative; also − sign/icon |
| expenseContainer | #FBE6EA | #482936 | Expense background |
| warning | #9A610D | #FFD38B | Over-budget warning, lock/error context |
| warningContainer | #FFF0D2 | #46351E | Soft amber status |
| danger | #B43B56 | #FFA8B8 | Destructive actions/errors |
| disabled | #B0A9BF | #777086 | Disabled controls (clear state) |
| chartFood | #6E59E0 | #B6AAFF | Food category series |
| chartTransport | #1B8A6D | #7FE0BC | Transport series |
| chartEducation | #B87414 | #FFD38B | Education series |
| chartOther | #8474BD | #9487CA | Other/category series |

Light chart colours were darkened in 1.1: the first versions measured 2.99, 1.92 and 2.50:1 on white, under the 3:1 minimum for graphics. The new ones measure 4.28, 3.79 and 4.03:1. The donut draws the three largest categories plus “Other”; the list beneath it shows every category with its exact amount. `outline` is decorative only (1.27:1), so input fields use a filled surface with an onSurfaceVariant border.

Rules: normal text contrast target >=4.5:1 and large text >=3:1 (WCAG AA goal); check actual background, focus rings and interactive marks. Chart segments have labels/legend and amounts, not color alone. Red/green status includes signs and labels. Use a strong color for important alerts, soft container backgrounds for categories. Avoid pure black/white over large areas in dark mode except high-contrast necessary text.

## 3. Typography, spacing, shapes and motion
### Typography
Recommended locally bundled, properly licensed **Plus Jakarta Sans** (400/500/600/700) or system font fallback until font rights/files approved. Use numeric tabular figures where font supports them. Test glyphs, decimal/group separators, currency symbols, emoji and accessibility scaling; provide fallback for missing glyphs. Do not load fonts over internet in V1.

| Role | Proposed size / line height | Weight | Usage |
|---|---|---:|---|
| Display | 32 / 40 sp | 700 | Balance, amount input, big progress |
| Headline | 24 / 32 sp | 700 | Page title, onboarding headline |
| Title large | 20 / 28 sp | 700 | Section/page group |
| Title | 16 / 24 sp | 600 | Card header, transaction name |
| Body | 14 / 22 sp | 400 | Description, form text, readable content |
| Body strong | 14 / 22 sp | 600 | Amounts, selected labels |
| Label | 12 / 18 sp | 500/600 | Field label, date, helper, chip |
| Caption | 12 / 18 sp | 400 | Secondary text; keep meaningful text readable |

Do not cap text scale simply to retain card appearance. At 1.3–2x line lengths may expand/reflow; use wrapping/vertical layout rather than shrinking text or amount. For extremely long notes, allow full readable detail view. No unnecessary uppercase tracking on body copy.

### Spacing grid and dimensions
- 4 dp base; tokens 4, 8, 12, 16, 20, 24, 32, 40, 48, 64. Typical compact horizontal padding 16; standard 20; expanded 24/32.
- Card padding 16–20; header-to-content gap 12–16; between major sections 24; inside list rows 12.
- Touch area ~48×48 dp or larger; primary action min 52 dp high; icon visual 20–24 with padded touch area.
- Radius tokens 8 (small), 12 (fields/chips), 16 (cards), 24 (hero/large), fully rounded badges. Use one subtle border/elevation, not heavy shadows everywhere.
- List row min 64 dp, grow for text. Form field min 56 dp, multiline note grows. Bottom bar respects system navigation/gesture insets; main content scrolls without hiding actions.
- Use Material 3 components customized with theme tokens and accessible focus/pressed/disabled/loading states.

### Motion
- Animate state changes with simple Flutter implicit animation, 150–250 ms for small transitions, 250–350 ms page transitions where appropriate, no gratuitous loops or flashing.
- Pip idle/cosmetic state only when visible, one brief success animation after eligible award, no blocking animation. Respect reduced motion (static fallback), battery and accessibility. Rive optional after approved asset and performance test.
- Haptic feedback optional for successful save or selection; honor device settings and do not vibrate unnecessarily. Native system splash ends as soon as app ready; no artificial delays.

## 4. Layout and responsiveness
Proposed width classes based on available Flutter logical pixels (not physical screen dimensions):
- Compact <600: single column, bottom navigation with central Add, app bar, scrollable content. Optimize 320–430 width and keyboard.
- Medium 600–839: use more generous margins or two-column summaries; prefer navigation rail if touch/accessibility tests support it; forms max width ~600.
- Expanded >=840: navigation rail + master/detail or two-column Dashboard/Insights, maximum comfortable reading width; avoid stretching forms or charts across entire tablet.
- Use LayoutBuilder, SafeArea, MediaQuery.sizeOf/textScaler, Flexible/Expanded, Wrap and scrollable slivers. Never scale a 390px fixed screenshot to fit all devices.
- Handle keyboard viewInsets, edge-to-edge Android, landscape, display cutout, gesture navigation, large text, RTL-ready start/end padding, split-screen/foldables where supported.
- Page hierarchy: safe area -> header -> scrollable content -> optional action footer/bottom navigation -> system insets. Forms use sticky footer only if it remains visible and does not cover the keyboard.
- Test compact at 320, 360 and 390 dp; medium 600/768; expanded 840/1024; portrait and landscape; large fonts and TalkBack.

## 5. Navigation and routes
The four persistent destinations share a stateful shell; center Add opens a modal/form. Deep links/route parameters validate IDs, with graceful not-found. Back returns to previous meaningful screen; dirty forms prompt before discarding.

```mermaid
flowchart TD
  A[Splash and secure bootstrap] --> B{First launch?}
  B -->|Yes| AG[Neutral age screen]
  AG --> C[Onboarding]
  C --> D[Local setup]
  D --> H[Home]
  B -->|No| L{App lock enabled?}
  L -->|No| H
  L -->|Yes| U[Unlock via device credential]
  U --> H
  H --> T[Add expense/income]
  T --> H
  H --> E[Ledger]
  E --> V[Transaction detail]
  V --> X[Edit transaction]
  H --> I[Insights]
  I --> J[Budgets]
  J --> K[Budget create/detail/edit]
  I --> G[Savings goals]
  G --> M[Goal create/detail/edit]
  H --> Q[Quest]
  Q --> W[Achievements]
  H --> S[Settings]
  S --> CY[Categories]
  S --> DA[Data & export]
  S --> P[Privacy & about]
  S --> AL[App lock settings]
  S --> LO[Login - inactive]
  LO --> SU[Sign up - inactive]
  LO --> FP[Forgot password - inactive]
```

### Complete route inventory (25 screens)
| ID | Screen | Route/state | Primary action |
|---|---|---|---|
| S01 | Splash | /splash (bootstrap) | Automatic route, retry if safe failure |
| S02 | Onboarding | /onboarding | Continue / skip |
| S03 | Local setup/profile | /setup (edit variant) | Start / save |
| S04 | Home dashboard | /home | Add expense, add income |
| S05 | Add expense | /transactions/new?type=expense | Save expense |
| S06 | Add income | /transactions/new?type=income | Save income |
| S07 | Transaction history / ledger | /ledger | Search/filter, view entry |
| S08 | Transaction details | /transactions/:id | Edit / delete |
| S09 | Edit transaction | /transactions/:id/edit | Save changes |
| S10 | Category management | /settings/categories | Add/edit/archive |
| S11 | Financial analytics / Insights | /insights | Select period, view breakdown |
| S12 | Budgets | /insights/budgets | Create budget |
| S13 | Budget detail/create/edit | /insights/budgets/:id or /new | Save / archive |
| S14 | Savings goals | /insights/goals | Create goal |
| S15 | Goal detail/create/edit | /insights/goals/:id or /new | Log savings / save |
| S16 | Virtual companion / Quest | /quest | View achievements / select unlocked outfit |
| S17 | Achievements | /quest/achievements | View milestone |
| S18 | Settings | /settings | Change preferences |
| S19 | Data & export | /settings/data | Export / backup / restore / delete |
| S20 | Privacy & about | /settings/about | Read policy / contact support |
| S21 | App lock settings | /settings/lock | Enable/change lock; OS unlock overlay |
| S22 | Neutral age screen | /age (first launch, and yearly) | Continue |
| S23 | Login (inactive) | /settings/account/login | Back |
| S24 | Sign Up (inactive) | /settings/account/sign-up | Back |
| S25 | Forgot Password (inactive) | /settings/account/forgot-password | Back |

S05/S06/S09 share transaction editor components, S13 and S15 reuse create/detail/edit variants; keep route behavior correct and do not inflate independent code. S01 auto-routes; global actual unlock prompt is separate supporting state, not an account-login screen.

## 6. Screen-by-screen detailed design and acceptance

### S01 — Splash / secure initialization
- **Purpose:** Recognizable brand while initialization runs, not a marketing delay.
- **Layout:** Center original icon/Pip emblem on solid lavender-white or deep dark background; small wordmark. Native Android 12+ splash configuration; no hardcoded fake status bar.
- **Behavior:** Auto-forward after key/database/settings initialization to first launch, locked state or Home. No sign-in/button on true splash. If initialization fails, show safe error screen with “Try again” or “Restore backup” if appropriate; do not wipe data.
- **Flutter:** Native splash assets + bootstrap screen, AsyncValue/typed status; correct platform system bar contrast.
- **Acceptance:** No visible white flash in dark mode where feasible, no artificial wait, no private records displayed before lock.

### S02 — Onboarding
- **Purpose:** Explain what the manual tracker does.
- **Layout:** Three swipeable page states under one screen: (1) record your income/expenses, (2) understand patterns and notes, (3) grow Pip with virtual XP. One original illustration per state, headline, 1–2 concise lines, pagination dots, Next button, Skip.
- **Copy:** “Make every rupee count.” “Remember where it went.” “Small habits, big progress.” Clarify no banking: “Record your money manually. No bank connection or account needed.”
- **Behavior:** Continue/skip -> S03; shown after S22; stored completion after setup, revisit via Settings only if desired.
- **Flutter:** PageView, accessible page indicator and buttons, SafeArea, scroll if large text; no auto-advance.
- **Acceptance:** Offline, all buttons work, no mandatory personal info, original art and accessible descriptions.

### S03 — Local setup & local profile
- **Layout:** Simple header “Make it yours”; optional display name, a currency selector (PKR default, USD, GBP, EUR), optional starting balance, theme preference if space. Info surface “Your records stay on this device.” Primary “Start my quest”.
- **Form:** Currency required; name optional; starting balance zero if blank, signed amount if explicitly chosen; validate precision. Initial setup edit variant permits name/theme change but protects currency from change once monetary entries exist. If user wants currency change after data recorded, explain limitations rather than mislabeling data.
- **Flutter:** Form, TextFormField, DropdownMenu or modal picker, typed controller. Keyboard next/done.
- **Acceptance:** No email, phone, password, sign-in, Supabase request. Correct default and readable invalid state.

### S04 — Home dashboard
- **Purpose:** Immediate recorded balance and quick actions; not a bank dashboard.
- **Layout:** Header greeting/name or “Your ledger” and date/period; right Settings icon. First hero card (deep plum gradient, separate period metadata) prominently shows all-time recorded balance; lower row shows all-time income and expense (or explicit selected period; never mix period silently). Two equal quick actions Add expense/Add income below, then small companion progress card (hideable), then recent transactions (3–5) and View all. On tablets, recent activity and companion/actions split columns.
- **Example:** Recorded balance PKR 8,450; income PKR 15,000; expense PKR 6,550; opening PKR 0. These are synthetic. Clear amounts and sign; show negative balance correctly. If total period selector added, balance label remains all-time vs period totals explicitly.
- **Empty:** “Start your ledger”; recorded balance from opening or 0; first transaction CTA; do not show mock entries.
- **Flutter:** CustomScrollView, SliverToBoxAdapter/SliverList, HomeSummaryCard, QuickActionCard, TransactionTile, QuestMiniCard, NavigationBar + action.
- **Acceptance:** Accessible amounts, no clipping; tap actions one step to forms; ledger updates immediately after save.

### S05 — Add expense
- **Layout:** Back/header “Add expense”, type segmented Expense/Income, top amount input with currency (large, focused where appropriate), category picker grid/list with icon and label, date/time default now (editable), description (title), optional multi-line “Notes / experience”, Save expense button. Do not demand notes.
- **Validation:** Amount positive and correct minor precision, category active/matches expense; date/time valid; text limits. Inline error below affected field, focus first invalid; save disabled only while pending, duplicate tap prevented. Prevent losing dirty draft when back.
- **Behavior:** Save atomically, show success snack/toast accessible status, return previous context or Ledger; optional XP message only if awarded. No automatic payment.
- **Flutter:** SegmentedButton, TextFormField, InputDecoration, date/time picker, modal bottom sheet CategoryPicker, form controller.
- **Acceptance:** Typical entry one primary action + amount/category/save; keyboard doesn't occlude button, offline works.

### S06 — Add income
- **Layout:** Same editor as expense, segmented Income selected, soft mint semantic accents; amount input, income category (Pocket money/Salary/Gift etc.), date, title, optional note, Save income.
- **Behavior:** Switching type prompts if incompatible category/dirty draft needs reset; keep coherent amount/date/notes where safe; no linked source account or bank picker.
- **Acceptance:** Balance increases and ledger shows positive sign/Income label; no duplicate saves.

### S07 — Transaction history / Ledger
- **Layout:** Header “Ledger” with add action, search field (“Search descriptions, notes…”), filter chips All/Expenses/Income plus Date and Category, period total (label scope), vertically grouped date sections with sticky heading if appropriate. Each transaction row: colored category icon, title, category/time, signed amount; tap for details. Use stable list ordering. Clear filters accessible.
- **States:** Empty new ledger -> Add entry CTA; no matching filters -> Reset filters; loading skeleton local DB initialization only; storage error -> retry.
- **Behavior:** Debounced search, typed category filter, active filters visible, paginated list; dates and totals match chosen filter. Archive category still displays historical label. No swipe-to-delete without clear confirmation/reversal.
- **Flutter:** SliverList/ListView.builder, search controller, ChoiceChip/FilterChip, modal filter sheet, Riverpod stream.
- **Acceptance:** Search long notes, filters and no results; scroll 10k records; plus/minus/labels not color alone.

### S08 — Transaction details
- **Layout:** Header back/title plus edit icon; rounded hero with category glyph and signed amount; type/category, recorded date and optional time, description, notes in full; metadata card; Edit and secondary Delete action. A user-created note remains editable/privacy-sensitive.
- **Behavior:** Edit -> S09; delete -> confirmation dialog showing specific item/amount and irreversible effect or implemented undo. Return Ledger afterwards. Missing/deleted ID -> safe not-found.
- **Flutter:** ListView, semantics, SelectableText if appropriate, destructive confirmation dialog.
- **Acceptance:** Long Unicode note wraps, no silent truncation; all details correct; no accidental deletion.

### S09 — Edit transaction
- **Layout:** Reuse S05/S06 editor prefilled, “Edit transaction”, Save changes, optional Cancel. Clearly show current type/category; confirm when changing type/category requires reset. No fake save.
- **Behavior:** Preserve original ID; atomically update and recompute effects; dirty exit confirmation; invalid state keeps draft and previous record unchanged.
- **Acceptance:** Edited dates and amounts update Home, Ledger, Insights and Budgets; category rules respected. XP not awarded again for edit.

### S10 — Category management
- **Layout:** Header with Add, Expense/Income tabs, grid/list of categories (icon/name, record count, archive status). Active list prominent; archived accessible via filter. Add/edit sheet: name, type if new, icon/tint choices, Save. Menu: Edit/Archive (and unarchive).
- **Behavior:** Prevent duplicate normalized name; referenced category never hard-deleted; clear archive confirmation, note existing history remains; custom icon from built-in approved set. Type fixed if referenced.
- **Flutter:** TabBar/SegmentedButton, ListTile, responsive dialog/bottom sheet, Form.
- **Acceptance:** Archived categories not offered for new entry, preserved history; categories distinguish income/expense.

### S11 — Financial analytics / Insights
- **Layout:** Header “Insights” + period selector Week/Month/Year (custom date if implemented). Summary card shows income, expenses, net for selected period. Main trend chart with labeled time axis and exact values via tooltip/tap. Donut chart category spending plus total in center and list below/beside: category, amount, share. Income/expense toggle if implemented and labels change accordingly. Budget and Savings goal entry cards below. Use distinct chart colors and original presentation, not exact reference arrangement.
- **Example December:** Expenses PKR 6,550; Food 2,750 (42.0% rounded), Transport 1,700 (26.0%), Education 1,100 (16.8%), Other 1,000 (15.3%). Independent rounding may total 100.1%; exact amounts authoritative. Income 15,000, net 8,450. Do not use mismatched graph sample data.
- **States:** No expenses -> accessible no-spending illustration + “Add an expense”; no divide-by-zero. If insufficient time points, meaningful empty/single-point display. Chart item focus and textual list.
- **Flutter:** FL Chart components with accessible semantic captions/data list, Riverpod period queries; no real-time financial advice.
- **Acceptance:** Match exact ledger filters and ranges; labels fit at larger text; category ratios correct; charts update after changes.

### S12 — Budgets overview
- **Layout:** Header “Budgets” month selector + Add; summary hero = overall monthly limit, amount used, remaining/over. Category budget cards with icon, limit, spend, remaining and progress; optional status “Over budget” with amount. No double count overall and category budgets.
- **Copy Last Month's Budget:** secondary button under the month selector; on an empty month it is the main action beside “Create budget”. If the month already has budgets, a dialog says what will happen (“3 budgets already exist in January”) with “Keep mine and add the missing ones” (default), “Replace matching budgets” and Cancel. Success message: “4 budgets copied. No transactions were added.” Disabled with the reason when last month has none.
- **Example:** Overall limit 10,000; spent 6,550 (65.5%); remaining 3,450. Food budget 4,000, used 2,750, remaining 1,250. Distinct “Overall” and “Category budgets” groups.
- **Copy states:** nothing to copy, copy in progress (button disabled), partial copy naming skipped archived categories, storage error with nothing changed.
- **States:** No overall budget -> create CTA, not fake zero limit; empty category list -> Add category budget. Archived past-month budgets under appropriate period.
- **Flutter:** LinearProgressIndicator with semantics and exact labels; query by period; BudgetCard.
- **Acceptance:** Overspent shows negative remainder/over-by amount; no gambling/financial-services language.

### S13 — Budget create/detail/edit
- **Layout:** Detail view header, progress hero with used/remaining and selected month; list relevant expenses; edit amount/category/scope (when safe), archive action. Create/edit variant: period, scope (overall/category), category if needed, limit amount, Save. Currency follows ledger.
- **Behavior:** Enforce max one active budget per scope/category/month; validate amount; archive confirm. View linked expense from list -> S08.
- **Acceptance:** Correct rules after edit/delete ledger transaction, category budget not combined into overall totals. Creation empty state and error states complete.

### S14 — Savings goals
- **Layout:** Header “Savings goals” + Create, goal cards (icon, name, saved/target, optional date, progress %, current status); Completed and Active filters if useful. Explain “Track what you've set aside; no money moves.” Goal progress visual distinct from expense budgets.
- **Example:** Headphones PKR 3,000 / 8,000 = 37.5% (38% rounded). Semester books 2,500 / 5,000; travel goal 1,000 / 6,000.
- **Behavior:** Tap opens S15; create new -> S15 create; no transfer/payout controls.
- **Acceptance:** Empty state, over-target amount, optional date, separate goal tracking, no automatic deduction from balance.

### S15 — Savings goal detail/create/edit
- **Layout:** Large goal name/icon, saved amount, target and progress, date; primary “Log savings” opens amount/date/note sheet, secondary “Record withdrawal”; entry history with +/- but explicitly manually tracked. Edit goal fields (name, target, icon, optional date); archive/delete confirmation.
- **Behavior:** Validate positive amount; withdrawal cannot exceed manually saved total; contributions can exceed target. Do not edit Ledger amount automatically. New/edit variant with target amount field/optional date; confirm changes.
- **Acceptance:** Progress updates atomically offline; no duplicate contribution, no balance changes, all labels clear.

### S16 — Virtual companion / Quest
- **Layout:** Header “Your quest”, achievements access; original Pip illustration center of soft violet card, total XP, level, next threshold and progress; daily/weekly recording/review habit checklist; unlocked/equipped outfits as small cards; option to hide companion in Settings.
- **Example:** 320 total XP, Level 3 (threshold 250), next level at 500; 180 XP to Level 4, within-level progress 70/250 = 28%. Do not label 320/500 as within-level progress; if using total-to-threshold, describe it correctly.
- **Behavior:** User cannot purchase XP, withdraw or redeem; rewards deterministic per Idea.md, no forced sharing. No extra award for money amount or repeated actions.
- **Flutter:** Reusable PipCompanion widget with static local asset + optional Rive state machine, reduced-motion fallback; progress semantics.
- **Acceptance:** True idempotent reward state, no data leak, no pressure or financial incentives. Show no animation if disabled.

### S17 — Achievements
- **Layout:** Progress header “Your milestones” with unlocked count, two-column badge grid on compact, 3–4 columns wider, each card label, icon, description/status and progress (if applicable). Locked badges clearly marked, not fake buttons. Tap opens simple explanation sheet with criteria/date.
- **Behavior:** Deterministic criteria, no randomness, no financial value. Accessibility: spoken state and progress, not visual lock symbol alone.
- **Acceptance:** Earned count matches actual database; no placeholder fake unlocks; achievement history survives restart.

### S18 — Settings
- **Layout:** Local profile card (name optional, “Local profile”; no email/login), grouped preferences: Appearance (Light/Dark/System), Currency (locked when data exists with explanation), Categories, Companion visibility, optional language if actually supported; Privacy and data group -> S19, S20, S21.
- **Behavior:** Theme applies instantly, saved; OS credential lock settings managed in S21; all rows with clear labels and chevron/toggle. App version footer from package info.
- **Flutter:** ListTile, SwitchListTile, RadioListTile dialog, theme provider.
- **Account row:** “Account: not available in this version” opens S23. No badge, prompt or reminder ever pushes it.
- **Acceptance:** All settings persist offline and after restart; the account row states plainly that accounts are unavailable.

### S19 — Data & export
- **Layout:** “Your data” card with local storage disclosure; actions Export CSV, Create encrypted backup, Restore encrypted backup; explicit safety information on portable files and cloud-disabled state. Separate destructive area “Delete all local data.”
- **Flows:** CSV: choose scope/period or all, warning readable file, OS share/save. Backup: prompt user passphrase + confirmation, strength/help, secure file save, reminder forgotten passphrase cannot restore. Restore: select OS file, enter passphrase, validate, preview counts/version/date, confirm replace, result. Delete all: show consequences and external copies caveat; explicit confirmation and final action.
- **Error:** Invalid/corrupt/oversized file, wrong passphrase, cancellation, lack of storage, migration failure; preserve original data and clear sensitive input.
- **Flutter:** OS file picker/share_plus, modal confirmations, secure TextFormField obscureText, progress indicator, typed errors. No broad storage permissions.
- **Acceptance:** User-initiated only; no silent upload/no plaintext secret; local deletion complete as specified; privacy warnings accurate.

### S20 — Privacy & About
- **Layout:** Brand icon/name, version/build from actual app; concise description, privacy policy row opening public URL plus in-app readable policy content, support/feedback contact, open-source licenses (Flutter LicensePage), no cash reward disclaimer, data handling summary. Avoid false claims.
- **Copy example:** “PocketQuest records personal expenses and income. It does not hold or transfer money. Virtual XP is not redeemable. Financial records are stored locally in this version.” Only claim encryption if verified in built release. User exports may be readable; explain delete/backup behavior accurately.
- **Flutter:** About/LicensePage, url_launcher, scrollable accessible text, safe handling if external browser unavailable. Public policy and support placeholders must be replaced before release.
- **Acceptance:** Current policy URL publicly accessible and app link works; version accurate; no misleading store/legal copy.

### S21 — App lock settings + global unlock
- **Layout:** Shield/fingerprint icon, heading “Protect your ledger”, concise explanation; switch “App lock”, secondary “Lock on return” and reviewed timeout options; supported-device status and neutral fallback note. Actual lock screen: opaque background, brand, “Unlock PocketQuest” action invokes OS device credential; no private record preview.
- **Behavior:** Enable only after OS auth success, disable/change requires existing verified credential when appropriate; use supported PIN/pattern/biometric flow; cancellation stays locked; no raw stored PIN. Unsupported device shows why unavailable; cannot silently bypass if already configured and auth fails. Safe recovery plan documented.
- **Flutter:** local_auth, app lifecycle observer, route guard, prevent hidden-route leaks; platform-specific native config and tests.
- **Acceptance:** Lock when returning based on setting, cold launch, process restart, deep link/retry; no private dashboard before unlock. App lock is not advertised as DB encryption.

### S22 — Neutral age screen
- **Purpose:** Learn the age band without encouraging a false answer. Runs before onboarding and again after 12 months.
- **Layout:** Heading “When were you born?”, one line “We only keep your age group, and only on this device.”, a Month and a Year field, Continue. Plain and calm: no Pip, no reward, no colour cue.
- **Neutrality:** Nothing preselected, no minimum age shown, no “you must be…” text, no different outcome announced. The year list covers all plausible years and does not open at a particular age.
- **Behaviour:** Convert to a band, store band and date, discard month and year. When a band would be ambiguous within the birth month, use the younger band. Every band continues to the same onboarding.
- **Flutter:** Two DropdownMenu fields, inline error text, 48 dp targets, works at 200% text.
- **Acceptance:** No network call; the entered date is not in the database, logs or backup; future or empty input is rejected with neutral wording; Back cannot skip the screen.

### S23–S25 — Login, Sign Up, Forgot Password (inactive in V1)
- **Purpose:** Show the planned account flow without operating it. Reached only from Settings; never shown at launch and never blocking.
- **Layout:** A notice first: “Accounts are not available in this version. Your records are stored on this device only.” Below it the planned form: S23 email, password, Log in, links to S24 and S25; S24 email, password, confirm password, Create account; S25 email, Send reset link. An enabled “Back to settings” button closes each screen.
- **Behaviour:** Fields and submit buttons are disabled, so no credential can be typed. No controller stores text, no autofill hints, no fake loading or success. Links between the three screens and Back work. The notice comes first in the TalkBack order.
- **Under 18:** The same screens. The later active version stays closed to under-18 users until a parental-consent flow is approved.
- **Flutter:** One shared form scaffold with three field lists; TextField(enabled: false), FilledButton(onPressed: null).
- **Acceptance:** Tapping or pasting into any field changes nothing; no text claims an account, sign-in or email; disabled text still meets 4.5:1 because the screen is meant to be read.

## 7. Reusable component library and Flutter mapping
Create a cohesive Material 3 theme and reusable semantic widgets. Avoid oversized generic component abstraction; extract after repeated usage. Choose actual Flutter widgets rather than drawing inaccessible controls.

| Component | Design / variant contract | Flutter implementation |
|---|---|---|
| AppScaffold | safe insets, shell/no shell, optional footer, accessible page title | Scaffold + SafeArea + adaptive rail/bar |
| PageHeader | title, optional subtitle, back, one/two meaningful actions | AppBar/custom sliver |
| PocketNavigation | Home/Ledger/Add/Insights/Quest, selected icon+text, central action | NavigationBar or custom accessible layout; NavigationRail wider |
| PrimaryButton | 52 dp, full-width where forms, disabled/loading/pressed/focus | FilledButton |
| SecondaryButton | neutral outline/soft accent, no false CTA | OutlinedButton/TextButton |
| IconAction | 48 dp targets with tooltip/label | IconButton |
| MoneyText | exact currency, sign, tabular font, grow/wrap | Text/RichText, Semantics |
| BalanceHero | gradient, label, all-time figure, two summaries | Card/DecoratedBox + Column/Wrap |
| SummaryCard | label/value/period, no repeated unnecessary copy | Card |
| TransactionTile | icon/category, description, amount/time, chevron as needed | ListTile/custom Row with Expanded |
| TransactionEditor | shared across create income/expense/edit; dirty state, validation | Form/Controller + TextFormField |
| CategoryChip/Picker | icon, selected state, label, scroll/reflow, no color-only | ChoiceChip/FilterChip/Modal bottom sheet |
| PeriodSelector | accessible segmented week/month/year, custom range picker if enabled | SegmentedButton/DateRangePicker |
| SearchField | search action/clear, debounced state, accessible | SearchBar/TextField |
| ExpenseDonut | labeled total & category percentage/amount list, empty state | fl_chart PieChart + Semantics |
| TrendChart | axis labels/units, selected point summary | fl_chart BarChart + textual alternative |
| BudgetCard | month/category, used/limit/remaining, over state | Card + LinearProgressIndicator |
| GoalCard | saved/target/date, actual progress, manual label | Card + LinearProgressIndicator |
| PipCompanion | approved static art or optional Rive, scale/idle/success, hidden fallback | Image.asset/AnimatedSwitcher |
| XPProgress | XP total, level, next threshold, semantic text | Progress indicator + labels |
| AchievementTile | lock/unlocked/earned date/status, readable criteria | Card + InkWell when actionable |
| EmptyState | small original illustration/icon, clear reason, one action | Column/Image/Icon/Button |
| ErrorState | reason in safe language, Retry/Back; no stack trace | Card/SnackBar/dialog |
| LoadingState | structure-aware skeleton or brief indeterminate state, no artificial delay | ProgressIndicator/placeholder |
| ConfirmDialog | contextual item + consequence, cancel/destructive action | AlertDialog |
| FormField | persistent label, helper/error, min size, keyboard semantics | TextFormField/InputDecoration |
| SettingsRow | category, current value, actionable label | ListTile/SwitchListTile |
| PrivacyNotice | short fact + contextual link, no overclaims | Card + TextButton |
| SecureUnlock | opaque screen, OS auth action, safe error | route guard + local_auth |

### Flutter token skeleton (illustrative)
The agent must implement and test actual code; names below are proposed constants, not generated source.
```dart
abstract final class PQSpacing {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32;
}
abstract final class PQRadii {
  static const double field = 12, card = 16, hero = 24;
}
// Build ThemeData(useMaterial3: true) with explicit light/dark ColorScheme,
// TextTheme, input/card/button/navigation themes and a ThemeExtension for
// income, expense, warning, chart categories and hero gradient.
// Use Theme.of(context) / extensions, not direct scattered hexadecimal values.
```
Components must have normal, pressed/focused, selected, disabled, loading, empty and error states where appropriate. Do not fake interaction in release build.

## 8. Key wireframes (structure, not pixel-copy)
### Compact Home
```text
┌─────────────────────────────────┐
│ Your ledger              ⚙     │
│ Monday · 28 Dec                 │
│ ┌─────────────────────────────┐ │
│ │ Recorded balance            │ │
│ │ PKR 8,450.00                │ │
│ │ + Income         − Expenses │ │
│ │   15,000.00         6,550.00 │ │
│ └─────────────────────────────┘ │
│ [− Add expense]  [+ Add income] │
│ [Pip] Level 3 · 320 XP     ›    │
│ Recent activity        View all │
│ Food  Lunch            −350.00  │
│ Bus   Campus bus       −120.00  │
│ Cash  Pocket money   +5,000.00  │
│                                 │
│ Home Ledger  [ + ] Insights Quest│
└─────────────────────────────────┘
*Actual nav has five equal positions: Home | Ledger | Add | Insights | Quest.
```

### Transaction editor
```text
[Back] Add expense
[ Expense | Income ]
Amount • PKR
          350.00
Category [Food & dining]
Date/time [28 Dec, 12:40]
Description [Lunch with friends]
Notes / personal experience (optional)
[Tried the new campus café...]
[Save expense]
```

### Insights
```text
Insights                  [Month]
[ Week | Month | Year ]
Income       Expenses        Net
15,000       6,550          8,450
[Spending trend with labeled dates]
Spending breakdown
[Donut total 6,550]   Food      2,750
                      Transport 1,700
                      Education 1,100
                      Other     1,000
[Budgets]               [Savings goals]
```
### Goals / Quest
```text
Savings goals                 [+]
Headphones     3,000 / 8,000
██████░░░░░░░░ 38%
Semester books 2,500 / 5,000
███████░░░░░░░ 50%

Your quest                  ✧
          [Original Pip]
Level 3        320 total XP
[Within-level progress 28%]
180 XP to Level 4
[Recording habit] [Review habit]
[Unlocked outfits] [Achievements]
Virtual XP has no cash value.
```
Implement using adaptive constraints rather than fixed ASCII proportions.

## 9. UX behavior and supporting overlays
- **Amount validation:** "Enter an amount greater than zero." "Use up to 2 decimal places for PKR." Do not accept invalid silently. If amount exceeds app's safe range, show explicit error.
- **Copy budgets:** “January already has 3 budgets. Keep yours and add only the missing ones?” Replacing needs its own explicit choice.
- **Under 13:** support and external links show “Ask a grown-up to help with this” in place of the link.
- **Unsaved draft:** “Discard unsaved changes?” Cancel keeps form, discard navigates.
- **Delete transaction:** “Delete this expense?” Mention amount/name and ledger effect; confirmation.
- **Save success:** brief accessible “Expense saved”/“Income saved”; XP only if actually earned; user returns to intended route. No long animation.
- **Empty ledger:** show 0/starting balance, meaningful CTA rather than demo rows.
- **No category data:** no fabricated chart; offer Add expense or change date.
- **Offline:** Optional one-line “Works offline” only when helpful. Do not show constant offline warning when core local operations are normal.
- **Database/loading:** neutral skeleton only while genuine work in progress; disable save during mutation, show retry on storage error; never stall for network or blank screens.
- **App lock:** modal OS auth with actual state; after failure/cancel do not reveal ledger.
- **File picker/export/restore:** user-cancelled is not an error; wrong passphrase/corrupt file gives safe feedback and no mutation. Confirm replace and delete separately.
- **Chart interactions:** tap/focus points shows category/date, amount and period; labels visible; screen-reader list is equivalent.
- **Accessibility:** all dialogs support keyboard and back/focus; visible labeled controls, screen reader announces errors without leaking private notes; no motion dependency.
- **Not-found:** “This transaction is no longer available” with Back to ledger.
- **Privacy support:** external link failure explained, policy summary remains readable offline. Feedback form must not solicit real financial data.

## 10. Original asset direction and store listing
Create approved original artwork; these are asset specifications, not generated files.
| Asset | Proposed file | Notes |
|---|---|---|
| Wordmark | assets/branding/logo.png | Distinct typography and original icon |
| Adaptive icon foreground | assets/branding/icon_foreground.png | Central Pip/abstract ledger sprout; test mask safe area |
| Icon base | assets/branding/icon.png | High quality original launcher asset |
| Splash | assets/branding/splash.png | Simple emblem; Android 12+ native masking checks |
| Companion idle | assets/illustrations/pip_idle.webp | Original silhouette, transparent or compatible background |
| Companion success | assets/illustrations/pip_success.webp | Subtle smile/sprout; no currency rain |
| Onboarding 1–3 | assets/illustrations/onboarding_*.webp | Related visual language, not copied reference |
| Empty state | assets/illustrations/empty_ledger.webp | Calm, optional small graphic |
| Optional Rive | assets/animations/pip.riv | Original asset/license, state names reviewed, static fallback |
| Fonts | assets/fonts/*.ttf + license | Licensed and locally bundled; test weights |
| Play listing | docs/release/store-assets/ | Actual app screenshots, original feature graphic, icon; check Play current sizes |

Store screenshots should be captured from final functioning build with synthetic transactions: Home, Add expense with notes, Ledger, Insights chart, Savings, Quest; optionally dark mode. Do not submit a UI concept screenshot as proof of implemented functionality. Avoid personal identity or real records. The app is for all ages, so listing art must be suitable for children without presenting the app as made mainly for under-13s. Feature graphic uses original icon and simple product benefit; no misleading rewards or output claims. No protected brand/art from reference image.

## 11. Design skills and handoff workflow
1. UX designer reads Idea.md for actual ledger/savings/XP behavior; builds information architecture and route flow.
2. Design-system skill: establish tokens, light/dark modes, typography, states and reusable components before individual screens.
3. Mobile design skill: produce editable high-fidelity screens using original design language; phone + tablet; use representative longest copy/amount. When working in Figma, relevant available skill directions are figma:figma-use, figma:figma-generate-design, figma:figma-generate-library, figma:figma-add-prototyping and figma:figma-spec (read current instructions, create editable semantic layers). Figma is optional and no Figma file is delivered by this Markdown.
4. Character/illustration skill: original Pip concept, review palette/silhouette, icon, onboarding and static/reduced motion states; source/license tracker; not a copy of any existing app mascot.
5. Flutter engineering skill: translate into responsive widgets with ThemeData/ThemeExtension, semantic components and stable data binding; never convert flattened screenshot into UI.
6. Accessibility skill: contrast, TalkBack/focus, 48 dp targets, 200% font, charts and reduced motion; record results.
7. QA skill: screenshot/golden and actual device check for every S01–S25 and operational states; verify correct finance values, OS auth, keyboard and persistence.
8. Handoff skill: annotates route ID, component mapping, token, layout constraints, provider/repository, states, content copy, accessibility semantics, and acceptance test. Keep versioned design spec aligned with implementation changes. No new feature outside scope without owner approval.

### Figma board structure (if requested later)
- 00 Foundations (color/style tokens, text, spacing, accessibility)
- 01 Components (variants, form controls, status, chart/goal/XP)
- 02 Compact screens (S01–S25)
- 03 Dark screens (all supported routes)
- 04 Responsive layouts (Home, Ledger, Insights, form, Settings)
- 05 Flows & overlays (onboarding, expense, edit, restore, lock, errors)
- 06 Assets & handoff (original art, specs, license source, store assets)

## 12. Design review checklist
- [ ] All 25 screen routes implemented or explicitly approved scope removed; connected navigation, real data and error handling.
- [ ] All visual components use approved tokens and typography; no copied screenshot/layout/assets.
- [ ] Sample values internally consistent; real calculations exact and integer-based.
- [ ] Empty/filtered/invalid/loading/disabled/error/success/dirty/destructive/locked states tested.
- [ ] Phone and tablet widths, portrait/landscape, keyboard, dark/light/system, large amounts, long notes and 200% font fit.
- [ ] TalkBack, semantic labels, high contrast, selected/negative/positive labels, chart alternatives and reduce motion.
- [ ] Original assets/licensing validated; no false monetary rewards, cash transfer, bank connection, sign-in or cloud claim.
- [ ] Actual privacy and support links verified, local data controls operational, reviewer can navigate app.
- [ ] Actual screenshots from release build, not illustrative concept; store content accurate.
- [ ] Design decisions recorded and approved; no claims this spec is a finished app or tested Figma design.

Reference standards: [Material 3](https://m3.material.io/), [Flutter adaptive UI](https://docs.flutter.dev/ui/adaptive-responsive), [Flutter accessibility](https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility), [WCAG 2.2](https://www.w3.org/TR/WCAG22/), [Flutter localization](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization). Verify selected SDK/component behavior and actual contrast in implementation.
