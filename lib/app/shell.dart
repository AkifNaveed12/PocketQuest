import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';

/// Four persistent tabs plus a central Add action: bottom bar on phones, rail from 600 dp.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _addSlot = 2;

  void _openTab(int branch) =>
      shell.goBranch(branch, initialLocation: branch == shell.currentIndex);

  void _add(BuildContext context) => context.push('/transactions/new');

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tabs = [
      (Icons.home_outlined, Icons.home, t.navHome),
      (Icons.receipt_long_outlined, Icons.receipt_long, t.navLedger),
      (Icons.insights_outlined, Icons.insights, t.navInsights),
      (Icons.spa_outlined, Icons.spa, t.navQuest),
    ];

    if (MediaQuery.sizeOf(context).width >= 600) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              // Scrolls so large text or a short landscape window cannot overflow.
              LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: NavigationRail(
                        labelType: NavigationRailLabelType.all,
                        leading: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: Space.sm,
                          ),
                          child: FloatingActionButton(
                            elevation: 0,
                            tooltip: t.navAdd,
                            onPressed: () => _add(context),
                            child: const Icon(Icons.add),
                          ),
                        ),
                        selectedIndex: shell.currentIndex,
                        onDestinationSelected: _openTab,
                        destinations: [
                          for (final (icon, selected, label) in tabs)
                            NavigationRailDestination(
                              icon: Icon(icon),
                              selectedIcon: Icon(selected),
                              label: Text(label),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: shell),
            ],
          ),
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final branch = shell.currentIndex;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: branch < _addSlot ? branch : branch + 1,
        onDestinationSelected: (slot) => slot == _addSlot
            ? _add(context)
            : _openTab(slot < _addSlot ? slot : slot - 1),
        destinations:
            [
              for (final (icon, selected, label) in tabs)
                NavigationDestination(
                  icon: Icon(icon),
                  selectedIcon: Icon(selected),
                  label: label,
                ),
            ]..insert(
              _addSlot,
              NavigationDestination(
                icon: CircleAvatar(
                  radius: 16, // matches the 32 dp indicator, so labels align
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: const Icon(Icons.add),
                ),
                label: t.navAdd,
              ),
            ),
      ),
    );
  }
}
