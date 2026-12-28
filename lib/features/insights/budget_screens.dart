import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/money.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/state_message.dart';
import '../../l10n/app_localizations.dart';
import '../categories/category_icons.dart';
import '../ledger/entry_tile.dart';
import '../ledger/ledger_repository.dart';
import 'budget_repository.dart';
import 'period_bar.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  var _period = Period.containing(PeriodKind.month, DateTime.now());
  bool _copying = false;

  String get _month => monthKey(_period.start);

  void _create() => showFormSheet<void>(context, _BudgetForm(month: _month));

  Future<void> _copy(List<BudgetStatus> mine, List<BudgetStatus> last) async {
    final t = AppLocalizations.of(context);
    final targets = {for (final s in mine) s.budget.categoryId};
    final matching = last
        .where((s) => targets.contains(s.budget.categoryId))
        .length;
    var replace = false;
    if (mine.isNotEmpty) {
      final answer = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(t.copyClashTitle(periodLabel(_period), mine.length)),
          content: Text(t.copyClashBody(matching)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            if (matching > 0)
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(t.copyReplace),
              ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.copyKeep),
            ),
          ],
        ),
      );
      if (answer == null) return;
      replace = answer;
    }
    setState(() => _copying = true);
    try {
      final result = await ref
          .read(budgetRepositoryProvider)
          .copyLastMonth(_month, replace: replace);
      if (!mounted) return;
      showNotice(
        context,
        [
          t.copied(result.copied),
          if (result.skippedArchived.isNotEmpty)
            t.copySkipped(result.skippedArchived.join(', ')),
        ].join(' '),
      );
    } on Exception {
      if (mounted) showNotice(context, t.saveFailed);
    } finally {
      if (mounted) setState(() => _copying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final state = ref.watch(budgetsProvider(_month));
    final last = ref.watch(budgetsProvider(previousMonth(_month))).value;
    final budgets = state.value;

    final body = <Widget>[
      PeriodBar(period: _period, onChanged: (p) => setState(() => _period = p)),
      const SizedBox(height: Space.sm),
    ];
    if (budgets != null && last != null) {
      final overall = budgets.where((s) => s.category == null).firstOrNull;
      final byCategory = budgets.where((s) => s.category != null).toList();
      final copy = OutlinedButton.icon(
        onPressed: _copying || last.isEmpty ? null : () => _copy(budgets, last),
        icon: const Icon(Icons.copy_all_outlined),
        label: Text(t.copyLastMonth),
      );
      if (budgets.isEmpty) {
        body.addAll([
          Text(t.noBudgets, style: theme.textTheme.titleLarge),
          const SizedBox(height: Space.xs),
          Text(t.noBudgetsBody),
          const SizedBox(height: Space.lg),
          FilledButton(onPressed: _create, child: Text(t.createBudget)),
          const SizedBox(height: Space.sm),
        ]);
      }
      body.add(copy);
      if (last.isEmpty) {
        body.addAll([
          const SizedBox(height: Space.xs),
          Text(
            t.nothingToCopy,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ]);
      }
      if (overall != null) {
        body.addAll([
          const SizedBox(height: Space.xl),
          SectionTitle(t.overallBudget),
          _BudgetRow(status: overall, currency: currency),
        ]);
      }
      if (byCategory.isNotEmpty) {
        body.addAll([
          const SizedBox(height: Space.xl),
          SectionTitle(t.categoryBudgets),
          for (final s in byCategory) _BudgetRow(status: s, currency: currency),
        ]);
      }
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(t.budgets),
        actions: [
          IconButton(
            tooltip: t.createBudget,
            icon: const Icon(Icons.add),
            onPressed: _create,
          ),
        ],
      ),
      body: state.hasError
          ? LoadFailed(onRetry: () => ref.invalidate(budgetsProvider(_month)))
          : PageBody(children: body),
    );
  }
}

/// Limit, amount used and what is left, in words as well as in the bar.
class _BudgetFigures extends StatelessWidget {
  const _BudgetFigures({required this.status, required this.currency});

  final BudgetStatus status;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    final limit = status.budget.limitMinor, used = status.usedMinor;
    final over = status.remainingMinor < 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressLine(
          value: used / limit,
          color: over ? colors.expense : theme.colorScheme.primary,
        ),
        const SizedBox(height: Space.xs),
        Text(
          t.usedOf(
            formatMinor(used, currency),
            formatMinor(limit, currency),
            percent(used, limit),
          ),
        ),
        Text(
          over
              ? t.overBy(formatMinor(-status.remainingMinor, currency))
              : t.left(formatMinor(status.remainingMinor, currency)),
          style: theme.textTheme.titleMedium!.copyWith(
            color: over ? colors.expense : null,
          ),
        ),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.status, required this.currency});

  final BudgetStatus status;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = status.category;
    return MergeSemantics(
      child: InkWell(
        onTap: () => context.push('/insights/budgets/${status.budget.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                c == null ? Icons.all_inclusive : categoryIcon(c.iconKey),
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      c?.name ?? t.allSpending,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: Space.sm),
                    _BudgetFigures(status: status, currency: currency),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BudgetDetailScreen extends ConsumerWidget {
  const BudgetDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final currency = ref.watch(currencyProvider);
    final state = ref.watch(budgetProvider(id));
    final status = state.value;
    if (status == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.budget)),
        body: state.isLoading
            ? null
            : state.hasError
            ? LoadFailed(onRetry: () => ref.invalidate(budgetProvider(id)))
            : StateMessage(
                icon: Icons.search_off,
                title: t.notFoundTitle,
                actionLabel: t.goBack,
                onAction: () =>
                    context.canPop() ? context.pop() : context.go('/insights'),
              ),
      );
    }
    final month = Period.containing(
      PeriodKind.month,
      parseDay('${status.budget.periodMonth}-01'),
    );
    final filter = LedgerFilter(
      type: EntryType.expense,
      categoryId: status.budget.categoryId,
      period: month,
    );
    final entries = ref.watch(entriesProvider((filter, 100))).value;

    Future<void> remove() async {
      if (!await confirm(
        context,
        title: t.removeBudgetTitle,
        body: t.removeBudgetBody,
        action: t.removeLabel,
      )) {
        return;
      }
      try {
        await ref.read(budgetRepositoryProvider).archive(id);
        if (context.mounted) context.pop();
      } on Exception {
        if (context.mounted) showNotice(context, t.saveFailed);
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(status.category?.name ?? t.allSpending)),
      body: PageBody(
        children: [
          Text(periodLabel(month)),
          const SizedBox(height: Space.lg),
          _BudgetFigures(status: status, currency: currency),
          const SizedBox(height: Space.xl),
          FilledButton.icon(
            onPressed: () => showFormSheet<void>(
              context,
              _BudgetForm(month: status.budget.periodMonth, existing: status),
            ),
            icon: const Icon(Icons.edit_outlined),
            label: Text(t.changeLimit),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: remove,
            icon: const Icon(Icons.delete_outline),
            label: Text(t.removeBudget),
          ),
          const SizedBox(height: Space.xl),
          SectionTitle(t.expenses),
          if (entries != null && entries.isEmpty) Text(t.noExpensesYet),
          for (final row in entries ?? <LedgerRow>[])
            EntryTile(row: row, currency: currency),
          if (entries != null && entries.length == 100) Text(t.latest100),
        ],
      ),
    );
  }
}

class _BudgetForm extends ConsumerStatefulWidget {
  const _BudgetForm({required this.month, this.existing});

  final String month;
  final BudgetStatus? existing;

  @override
  ConsumerState<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends ConsumerState<_BudgetForm> {
  late final _limit = TextEditingController(
    text: widget.existing == null
        ? ''
        : editMinor(widget.existing!.budget.limitMinor),
  );
  late final String _id = widget.existing?.budget.id ?? const Uuid().v4();
  late String? _categoryId = widget.existing?.budget.categoryId;
  String? _limitError, _targetError;
  bool _saving = false;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final (minor, error) = readAmount(t, _limit.text);
    setState(() {
      _limitError = error;
      _targetError = null;
      _saving = minor != null;
    });
    if (minor == null) return;
    try {
      await ref
          .read(budgetRepositoryProvider)
          .save(
            id: _id,
            month: widget.month,
            categoryId: _categoryId,
            limitMinor: minor,
          );
      if (mounted) Navigator.pop(context);
    } on BudgetExists {
      if (mounted) setState(() => _targetError = t.budgetExists);
    } on Exception {
      if (mounted) setState(() => _limitError = t.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider).value ?? <Category>[];
    return SheetBody(
      title: widget.existing == null ? t.createBudget : t.changeLimit,
      children: [
        if (widget.existing == null) ...[
          DropdownButtonFormField<String?>(
            initialValue: _categoryId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: t.budgetFor,
              errorText: _targetError,
              errorMaxLines: 3,
            ),
            items: [
              DropdownMenuItem(child: Text(t.allSpending)),
              for (final c in categories)
                if (c.type == EntryType.expense && !c.isArchived)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
            ],
            onChanged: (id) => setState(() => _categoryId = id),
          ),
          const SizedBox(height: Space.lg),
        ],
        AmountField(
          controller: _limit,
          label: t.monthlyLimit,
          currency: ref.watch(currencyProvider),
          error: _limitError,
        ),
        const SizedBox(height: Space.lg),
        FilledButton(onPressed: _saving ? null : _save, child: Text(t.save)),
      ],
    );
  }
}
