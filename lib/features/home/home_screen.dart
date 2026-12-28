import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/money.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/entry_tile.dart';
import '../ledger/ledger_repository.dart';
import '../quest/pip.dart';
import '../quest/quest_rules.dart';
import '../quest/quest_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _all = LedgerFilter();
  static const _recent = (_all, 5);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final currency = ref.watch(currencyProvider);
    final totals = ref.watch(totalsProvider(_all));
    final recent = ref.watch(entriesProvider(_recent));
    final name = profile?.displayName;

    final Widget body;
    if (totals.hasError || recent.hasError) {
      body = LoadFailed(
        onRetry: () {
          ref.invalidate(totalsProvider(_all));
          ref.invalidate(entriesProvider(_recent));
        },
      );
    } else if (profile == null || !totals.hasValue || !recent.hasValue) {
      body = const SizedBox.shrink();
    } else {
      final rows = recent.requireValue;
      final summary = [
        _BalanceHero(
          opening: profile.openingMinor,
          totals: totals.requireValue,
          currency: currency,
        ),
        const SizedBox(height: Space.lg),
        const _QuickActions(),
        const _Companion(),
        const SizedBox(height: Space.xl),
      ];
      final activity = [
        if (rows.isEmpty) ...[
          Text(t.emptyLedgerTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: Space.xs),
          Text(t.emptyLedgerBody),
        ] else ...[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  t.recentActivity,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/ledger'),
                child: Text(t.viewAll),
              ),
            ],
          ),
          for (final row in rows) EntryTile(row: row, currency: currency),
        ],
      ];
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
      body = LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 760
            ? PageBody(
                maxWidth: 1040,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: column(summary)),
                      const SizedBox(width: Space.xxl),
                      Expanded(child: column(activity)),
                    ],
                  ),
                ],
              )
            : PageBody(children: [...summary, ...activity]),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(name == null ? t.homeTitle : t.homeGreeting(name)),
        actions: [
          IconButton(
            tooltip: t.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({
    required this.opening,
    required this.totals,
    required this.currency,
  });

  final int opening;
  final Totals totals;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final colors = PqColors.of(context);
    final text = Theme.of(context).textTheme;
    const white = Colors.white;
    const figures = [FontFeature.tabularFigures()];

    Widget part(IconData icon, String label, int minor) => MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: white, size: 18),
          const SizedBox(width: Space.xs),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.bodySmall!.copyWith(color: white)),
                Text(
                  formatMinor(minor, currency),
                  style: text.titleMedium!.copyWith(
                    color: white,
                    fontFeatures: figures,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.hero),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [colors.heroStart, colors.heroEnd],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.recordedBalance,
                    style: text.bodyMedium!.copyWith(color: white),
                  ),
                  Text(
                    formatMinor(opening + totals.net, currency),
                    style: text.displaySmall!.copyWith(
                      color: white,
                      fontFeatures: figures,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.lg),
            Wrap(
              spacing: Space.xl,
              runSpacing: Space.md,
              children: [
                part(Icons.add, t.allTimeIncome, totals.income),
                part(Icons.remove, t.allTimeExpenses, totals.expense),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final expense = FilledButton.icon(
      onPressed: () => context.push('/transactions/new'),
      icon: const Icon(Icons.remove),
      label: Text(t.addExpense),
    );
    final income = OutlinedButton.icon(
      onPressed: () => context.push('/transactions/new?type=income'),
      icon: const Icon(Icons.add),
      label: Text(t.addIncome),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (box.maxWidth < 300 * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              expense,
              const SizedBox(height: Space.sm),
              income,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: expense),
            const SizedBox(width: Space.md),
            Expanded(child: income),
          ],
        );
      },
    );
  }
}

/// A quiet link to Quest. Hidden together with Pip in Settings.
class _Companion extends ConsumerWidget {
  const _Companion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final xp = ref.watch(xpProvider).value;
    if (settings == null || !settings.companionVisible || xp == null) {
      return const SizedBox.shrink();
    }
    final level = levelFor(xp);
    final progress = levelProgress(xp);
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: MergeSemantics(
          child: InkWell(
            onTap: () => context.go('/quest'),
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    child: Pip(
                      size: 44,
                      outfit: outfitNamed(settings.equippedOutfit),
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t.levelNumber(level),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (progress != null) ...[
                          const SizedBox(height: Space.xs),
                          ProgressLine(
                            value: progress.done / progress.needed,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: Space.xs),
                          Text(
                            t.xpToNext(
                              progress.needed - progress.done,
                              level + 1,
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
