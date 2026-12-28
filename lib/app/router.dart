import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/database/tables.dart';
import '../core/widgets/state_message.dart';
import '../features/about/about_screen.dart';
import '../features/account/account_screens.dart';
import '../features/age/age_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/data/data_screen.dart';
import '../features/goals/goal_screens.dart';
import '../features/home/home_screen.dart';
import '../features/insights/budget_screens.dart';
import '../features/insights/insights_screen.dart';
import '../features/ledger/entry_detail_screen.dart';
import '../features/ledger/entry_editor_screen.dart';
import '../features/ledger/ledger_screen.dart';
import '../features/lock/lock_screens.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/quest/quest_screen.dart';
import '../features/settings/settings_screen.dart';
import '../l10n/app_localizations.dart';
import 'gate.dart';
import 'shell.dart';

GoRouter buildRouter(AppGate gate, {String initialLocation = '/home'}) =>
    GoRouter(
      initialLocation: initialLocation,
      refreshListenable: gate,
      redirect: (_, state) => gate.redirect(state.matchedLocation),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppShell(shell: shell),
          branches: [
            for (final (path, screen) in <(String, Widget)>[
              ('/home', const HomeScreen()),
              ('/ledger', const LedgerScreen()),
              ('/insights', const InsightsScreen()),
              ('/quest', const QuestScreen()),
            ])
              StatefulShellBranch(
                routes: [GoRoute(path: path, builder: (_, _) => screen)],
              ),
          ],
        ),
        _page('/age', (_) => const AgeScreen()),
        _page('/too-young', (_) => const TooYoungScreen()),
        _page('/onboarding', (_) => const OnboardingScreen()),
        _page('/setup', (_) => const ProfileScreen()),
        _page(
          '/transactions/new',
          (state) => EntryEditorScreen(
            type: state.uri.queryParameters['type'] == 'income'
                ? EntryType.income
                : EntryType.expense,
          ),
        ),
        _page(
          '/transactions/:id',
          (state) => EntryDetailScreen(id: state.pathParameters['id']!),
        ),
        _page(
          '/transactions/:id/edit',
          (state) => EditEntryScreen(id: state.pathParameters['id']!),
        ),
        _page('/insights/budgets', (_) => const BudgetsScreen()),
        _page(
          '/insights/budgets/:id',
          (state) => BudgetDetailScreen(id: state.pathParameters['id']!),
        ),
        _page('/insights/goals', (_) => const GoalsScreen()),
        _page(
          '/insights/goals/:id',
          (state) => GoalDetailScreen(id: state.pathParameters['id']!),
        ),
        _page('/quest/achievements', (_) => const MilestonesScreen()),
        _page('/settings', (_) => const SettingsScreen(), name: 'settings'),
        _page('/settings/profile', (_) => const EditProfileScreen()),
        _page('/settings/data', (_) => const DataScreen()),
        _page('/settings/lock', (_) => const LockSettingsScreen()),
        _page('/settings/about', (_) => const AboutScreen()),
        _page('/settings/categories', (_) => const CategoriesScreen()),
        for (final (path, kind) in [
          ('login', AccountScreenKind.logIn),
          ('sign-up', AccountScreenKind.signUp),
          ('forgot-password', AccountScreenKind.forgotPassword),
        ])
          _page('/settings/account/$path', (_) => AccountScreen(kind: kind)),
      ],
      errorBuilder: (context, _) {
        final t = AppLocalizations.of(context);
        return Scaffold(
          body: StateMessage(
            icon: Icons.search_off,
            title: t.notFoundTitle,
            actionLabel: t.backToHome,
            onAction: () => context.go('/home'),
          ),
        );
      },
    );

GoRoute _page(
  String path,
  Widget Function(GoRouterState state) build, {
  String? name,
}) => GoRoute(path: path, name: name, builder: (_, state) => build(state));
