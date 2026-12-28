import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/database/tables.dart';
import '../core/widgets/state_message.dart';
import '../features/account/account_screens.dart';
import '../features/age/age_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/home/home_screen.dart';
import '../features/ledger/entry_detail_screen.dart';
import '../features/ledger/entry_editor_screen.dart';
import '../features/ledger/ledger_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_screen.dart';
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
              ('/insights', _NotBuilt((t) => t.navInsights)),
              ('/quest', _NotBuilt((t) => t.navQuest)),
            ])
              StatefulShellBranch(
                routes: [GoRoute(path: path, builder: (_, _) => screen)],
              ),
          ],
        ),
        _page('/age', (_) => const AgeScreen()),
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
        _page('/settings', (_) => const SettingsScreen(), name: 'settings'),
        _page('/settings/profile', (_) => const EditProfileScreen()),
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

/// Stands in until each screen's phase lands; none may remain at release.
class _NotBuilt extends StatelessWidget {
  const _NotBuilt(this.title);

  final String Function(AppLocalizations t) title;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title(t))),
      body: StateMessage(
        icon: Icons.construction,
        title: t.notBuiltTitle,
        body: t.notBuiltBody,
      ),
    );
  }
}
