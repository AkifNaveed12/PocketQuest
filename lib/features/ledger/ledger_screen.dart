import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/money.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/state_message.dart';
import '../../l10n/app_localizations.dart';
import 'entry_tile.dart';
import 'ledger_repository.dart';

class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({super.key});

  @override
  ConsumerState<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends ConsumerState<LedgerScreen> {
  static const _pageSize = 50;

  final _search = TextEditingController();
  Timer? _debounce;
  var _filter = const LedgerFilter();
  // shortcut: re-reads the rows already shown on each page, move to keyset paging if profiling at 10k rows shows jank.
  int _limit = _pageSize;

  /// Kept while a longer page or new filter loads, so the list never blinks.
  List<LedgerRow>? _rows;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _apply(LedgerFilter filter) => setState(() {
    _filter = filter;
    _limit = _pageSize;
  });

  void _onSearch(String text) {
    setState(() {}); // shows or hides the clear button
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => _apply(_filter.copyWith(query: text)),
    );
  }

  void _clear() {
    _debounce?.cancel();
    _search.clear();
    _apply(const LedgerFilter());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    ref.listen(todayProvider, (_, today) {
      final kind = _filter.period?.kind;
      if (kind != null) {
        _apply(_filter.copyWith(period: () => Period.containing(kind, today)));
      }
    });
    final result = ref.watch(entriesProvider((_filter, _limit)));
    if (result.hasValue) _rows = result.value;
    final rows = _rows;

    final Widget body;
    if (result.hasError) {
      body = LoadFailed(
        onRetry: () => ref.invalidate(entriesProvider((_filter, _limit))),
      );
    } else if (rows == null) {
      body = const SizedBox.shrink();
    } else if (rows.isEmpty && !_filter.isActive) {
      body = StateMessage(
        icon: Icons.receipt_long_outlined,
        title: t.emptyLedgerTitle,
        body: t.emptyLedgerBody,
        actionLabel: t.addExpense,
        onAction: () => context.push('/transactions/new'),
      );
    } else {
      body = _list(t, rows);
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.navLedger)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: body,
          ),
        ),
      ),
    );
  }

  Widget _list(AppLocalizations t, List<LedgerRow> rows) {
    final currency = ref.watch(currencyProvider);
    final now = ref.watch(todayProvider);
    final theme = Theme.of(context);
    return NotificationListener<ScrollEndNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 600 && rows.length >= _limit) {
          setState(() => _limit += _pageSize);
        }
        return false;
      },
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            sliver: SliverList.list(
              children: [
                TextField(
                  controller: _search,
                  onChanged: _onSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: t.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: t.clearSearch,
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _search.clear();
                              _onSearch('');
                            },
                          ),
                  ),
                ),
                const SizedBox(height: Space.sm),
                _filters(t, now),
                const SizedBox(height: Space.sm),
                _TotalsLine(filter: _filter, currency: currency),
              ],
            ),
          ),
          if (rows.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: StateMessage(
                icon: Icons.search_off,
                title: t.noMatchesTitle,
                body: t.noMatchesBody,
                actionLabel: t.clearFilters,
                onAction: _clear,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                0,
                Space.lg,
                Space.xl,
              ),
              sliver: SliverList.builder(
                itemCount: rows.length,
                itemBuilder: (context, i) {
                  final day = rows[i].entry.localDate;
                  final tile = EntryTile(row: rows[i], currency: currency);
                  if (i > 0 && rows[i - 1].entry.localDate == day) return tile;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: Space.lg),
                      Semantics(
                        header: true,
                        child: Text(
                          dayLabel(t, day, now),
                          style: theme.textTheme.labelLarge!.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      tile,
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _filters(AppLocalizations t, DateTime now) {
    final categories = ref.watch(categoriesProvider).value ?? <Category>[];
    final selected = categories
        .where((c) => c.id == _filter.categoryId)
        .firstOrNull;
    String periodName(PeriodKind k) => switch (k) {
      PeriodKind.week => t.thisWeek,
      PeriodKind.month => t.thisMonth,
      PeriodKind.year => t.thisYear,
    };

    return Wrap(
      spacing: Space.sm,
      children: [
        for (final (type, label) in [
          (null, t.all),
          (EntryType.expense, t.expenses),
          (EntryType.income, t.income),
        ])
          ChoiceChip(
            label: Text(label),
            selected: _filter.type == type,
            onSelected: (_) => _apply(
              _filter.copyWith(
                type: () => type,
                categoryId:
                    selected != null && type != null && selected.type != type
                    ? () => null
                    : null,
              ),
            ),
          ),
        _MenuChip<PeriodKind>(
          label: _filter.period == null
              ? t.date
              : periodName(_filter.period!.kind),
          active: _filter.period != null,
          anyLabel: t.anyDate,
          options: [for (final k in PeriodKind.values) (k, periodName(k))],
          onPicked: (k) => _apply(
            _filter.copyWith(
              period: () => k == null ? null : Period.containing(k, now),
            ),
          ),
        ),
        _MenuChip<Category>(
          label: selected?.name ?? t.category,
          active: selected != null,
          anyLabel: t.anyCategory,
          options: [
            for (final c in categories)
              if (_filter.type == null || c.type == _filter.type)
                (
                  c,
                  _filter.type == null
                      ? '${c.name} (${c.type == EntryType.expense ? t.expense : t.income})'
                      : c.name,
                ),
          ],
          onPicked: (c) => _apply(_filter.copyWith(categoryId: () => c?.id)),
        ),
        if (_filter.isActive)
          ActionChip(
            avatar: const Icon(Icons.close, size: 18),
            label: Text(t.clearFilters),
            onPressed: _clear,
          ),
      ],
    );
  }
}

/// A filter chip that opens a menu whose first item removes the filter.
class _MenuChip<T extends Object> extends StatelessWidget {
  const _MenuChip({
    required this.label,
    required this.active,
    required this.anyLabel,
    required this.options,
    required this.onPicked,
  });

  final String label, anyLabel;
  final bool active;
  final List<(T, String)> options;
  final ValueChanged<T?> onPicked;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(onPressed: () => onPicked(null), child: Text(anyLabel)),
      for (final (value, name) in options)
        MenuItemButton(onPressed: () => onPicked(value), child: Text(name)),
    ],
    builder: (context, menu, _) => FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          const Icon(Icons.arrow_drop_down, size: 18),
        ],
      ),
      showCheckmark: false,
      selected: active,
      onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
    ),
  );
}

class _TotalsLine extends ConsumerWidget {
  const _TotalsLine({required this.filter, required this.currency});

  final LedgerFilter filter;
  final Currency currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final totals = ref.watch(totalsProvider(filter)).value;
    if (totals == null) return const SizedBox.shrink();
    return Text(
      '${filter.isActive ? t.totalsFiltered : t.totalsAll}: '
      '${t.income} ${formatMinor(totals.income, currency)}, '
      '${t.expenses} ${formatMinor(totals.expense, currency)}',
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
