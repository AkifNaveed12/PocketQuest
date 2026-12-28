import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/state_message.dart';
import '../l10n/app_localizations.dart';
import 'shell.dart';

GoRouter buildRouter({String initialLocation = '/home'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        _tab('/home', (t) => t.navHome, settingsAction: true),
        _tab('/ledger', (t) => t.navLedger),
        _tab('/insights', (t) => t.navInsights),
        _tab('/quest', (t) => t.navQuest),
      ],
    ),
    GoRoute(
      path: '/transactions/new',
      builder: (_, _) => _NotBuilt(title: (t) => t.navAdd),
    ),
    GoRoute(
      path: '/settings',
      builder: (_, _) => _NotBuilt(title: (t) => t.settings),
    ),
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

typedef _Label = String Function(AppLocalizations t);

StatefulShellBranch _tab(
  String path,
  _Label title, {
  bool settingsAction = false,
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (_, _) =>
          _NotBuilt(title: title, settingsAction: settingsAction),
    ),
  ],
);

/// Stands in until each screen's phase lands; none may remain at release.
class _NotBuilt extends StatelessWidget {
  const _NotBuilt({required this.title, this.settingsAction = false});

  final _Label title;
  final bool settingsAction;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title(t)),
        actions: [
          if (settingsAction)
            IconButton(
              tooltip: t.settings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
        ],
      ),
      body: StateMessage(
        icon: Icons.construction,
        title: t.notBuiltTitle,
        body: t.notBuiltBody,
      ),
    );
  }
}
