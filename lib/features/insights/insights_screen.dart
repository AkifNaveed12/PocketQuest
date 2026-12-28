import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/calendar.dart';
import '../../core/database/tables.dart';
import '../../core/money.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/ledger_repository.dart';
import 'insights_repository.dart';
import 'period_bar.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  var _period = Period.containing(PeriodKind.month, DateTime.now());
  var _type = EntryType.expense;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    ref.listen(todayProvider, (before, today) {
      // Follows the calendar only while showing the current period.
      if (before != null &&
          _period == Period.containing(_period.kind, before)) {
        setState(() => _period = Period.containing(_period.kind, today));
      }
    });
    final currency = ref.watch(currencyProvider);
    final filter = LedgerFilter(period: _period);
    final key = (_period, _type);
    final totals = ref.watch(totalsProvider(filter));
    final trend = ref.watch(trendProvider(key));
    final shares = ref.watch(byCategoryProvider(key));
    final expense = _type == EntryType.expense;

    final failed = totals.hasError || trend.hasError || shares.hasError;
    final sum = totals.value;
    final buckets = trend.value, rows = shares.value;
    return Scaffold(
      appBar: AppBar(title: Text(t.navInsights)),
      body: failed
          ? LoadFailed(
              onRetry: () {
                ref.invalidate(totalsProvider(filter));
                ref.invalidate(trendProvider(key));
                ref.invalidate(byCategoryProvider(key));
              },
            )
          : PageBody(
              children: [
                SegmentedButton<PeriodKind>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: PeriodKind.week, label: Text(t.week)),
                    ButtonSegment(
                      value: PeriodKind.month,
                      label: Text(t.month),
                    ),
                    ButtonSegment(value: PeriodKind.year, label: Text(t.year)),
                  ],
                  selected: {_period.kind},
                  onSelectionChanged: (s) => setState(
                    () =>
                        _period = Period.containing(s.first, _anchor(_period)),
                  ),
                ),
                PeriodBar(
                  period: _period,
                  onChanged: (p) => setState(() => _period = p),
                ),
                if (sum != null) _Summary(totals: sum, currency: currency),
                const SizedBox(height: Space.lg),
                Wrap(
                  spacing: Space.sm,
                  children: [
                    for (final type in EntryType.values)
                      ChoiceChip(
                        label: Text(
                          type == EntryType.expense ? t.expenses : t.income,
                        ),
                        selected: _type == type,
                        onSelected: (_) => setState(() => _type = type),
                      ),
                  ],
                ),
                const SizedBox(height: Space.lg),
                if (rows != null && buckets != null)
                  if (rows.isEmpty) ...[
                    SectionTitle(expense ? t.noSpending : t.noIncome),
                    const SizedBox(height: Space.xs),
                    Text(t.noDataBody),
                    const SizedBox(height: Space.lg),
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/transactions/new?type=${_type.name}'),
                      child: Text(expense ? t.addExpense : t.addIncome),
                    ),
                  ] else ...[
                    _Trend(
                      period: _period,
                      type: _type,
                      buckets: buckets,
                      currency: currency,
                    ),
                    const SizedBox(height: Space.xl),
                    _Breakdown(type: _type, rows: rows, currency: currency),
                  ],
                const SizedBox(height: Space.xl),
                const Divider(),
                NavRow(
                  icon: Icons.pie_chart_outline,
                  title: t.budgets,
                  value: t.budgetsRow,
                  onTap: () => context.push('/insights/budgets'),
                ),
                const Divider(),
                NavRow(
                  icon: Icons.flag_outlined,
                  title: t.goals,
                  value: t.goalsRow,
                  onTap: () => context.push('/insights/goals'),
                ),
              ],
            ),
    );
  }

  /// Switching week, month or year stays near today when today is in view.
  static DateTime _anchor(Period p) {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    return today.isBefore(p.start) || !today.isBefore(p.end) ? p.start : today;
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.totals, required this.currency});

  final Totals totals;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    Widget row(String label, int minor, Color? color) => MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              formatMinor(minor, currency),
              style: theme.textTheme.titleMedium!.copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(t.income, totals.income, colors.income),
            row(t.expenses, totals.expense, colors.expense),
            const Divider(height: Space.lg),
            row(t.net, totals.net, null),
          ],
        ),
      ),
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({
    required this.period,
    required this.type,
    required this.buckets,
    required this.currency,
  });

  final Period period;
  final EntryType type;
  final List<Bucket> buckets;
  final Currency currency;

  bool get _yearly => period.kind == PeriodKind.year;

  String _name(Bucket b) => _yearly
      ? DateFormat('MMMM', 'en').format(parseDay('${b.key}-01'))
      : DateFormat('EEE d MMM', 'en').format(parseDay(b.key));

  String _tick(int i) => switch (period.kind) {
    PeriodKind.week => DateFormat('E', 'en').format(parseDay(buckets[i].key)),
    PeriodKind.month => i % 7 == 0 ? '${i + 1}' : '',
    PeriodKind.year => DateFormat(
      'MMM',
      'en',
    ).format(parseDay('${buckets[i].key}-01')).substring(0, 1),
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final top = buckets.reduce((a, b) => b.minor > a.minor ? b : a);
    final summary = t.highest(_name(top), formatMinor(top.minor, currency));
    // Axis letters may grow, but only as far as the narrow columns allow.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(_yearly ? t.byMonth : t.byDay),
        Text(summary, style: muted),
        const SizedBox(height: Space.lg),
        Semantics(
          label: summary,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: top.minor / 100,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    leftTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (x, meta) => SideTitleWidget(
                          meta: meta,
                          child: Text(
                            _tick(x.toInt()),
                            style: muted,
                            textScaler: scaler,
                          ),
                        ),
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                      getTooltipItem: (group, _, _, _) => BarTooltipItem(
                        '${_name(buckets[group.x])}\n'
                        '${formatMinor(buckets[group.x].minor, currency)}',
                        theme.textTheme.labelLarge!.copyWith(
                          color: theme.colorScheme.onInverseSurface,
                        ),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (final (i, b) in buckets.indexed)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: b.minor / 100,
                            width: period.kind == PeriodKind.month ? 6 : 16,
                            color: type == EntryType.expense
                                ? theme.colorScheme.primary
                                : colors.income,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
              ),
            ),
          ),
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          title: Text(t.showAmounts, style: theme.textTheme.labelLarge),
          children: [
            for (final b in buckets)
              if (b.minor > 0)
                MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.xs),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 160, child: Text(_name(b))),
                        Text(formatMinor(b.minor, currency)),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({
    required this.type,
    required this.rows,
    required this.currency,
  });

  final EntryType type;
  final List<CategoryTotal> rows;
  final Currency currency;

  static const _named = 3;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final chart = PqColors.of(context).chart;
    final total = rows.fold(0, (sum, r) => sum + r.minor);
    final rest = rows.skip(_named).fold(0, (sum, r) => sum + r.minor);
    Color color(int i) => chart[i < _named ? i : _named];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          type == EntryType.expense ? t.whereItWent : t.whereItCameFrom,
        ),
        const SizedBox(height: Space.lg),
        // The list below carries the same figures for screen readers.
        ExcludeSemantics(
          child: SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    startDegreeOffset: -90,
                    centerSpaceRadius: 68,
                    sectionsSpace: 3,
                    sections: [
                      for (final (i, r) in rows.take(_named).indexed)
                        PieChartSectionData(
                          value: r.minor.toDouble(),
                          color: color(i),
                          radius: 26,
                          showTitle: false,
                        ),
                      if (rest > 0)
                        PieChartSectionData(
                          value: rest.toDouble(),
                          color: color(_named),
                          radius: 26,
                          showTitle: false,
                        ),
                    ],
                  ),
                  duration: Duration.zero,
                ),
                SizedBox(
                  width: 112,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatMinor(total, currency),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        for (final (i, r) in rows.indexed)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color(i),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: Space.md,
                      children: [
                        Text(
                          r.category.name,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          '${formatMinor(r.minor, currency)} · ${percent(r.minor, total)}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (rows.length > _named + 1)
          Text(
            t.otherColour,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
