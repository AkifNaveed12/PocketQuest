import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
import 'goal_repository.dart';

String _date(String key) => DateFormat('d MMM y', 'en').format(parseDay(key));

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final state = ref.watch(goalsProvider);
    final goals = state.value;
    void create() => showFormSheet<void>(context, const _GoalForm());
    return Scaffold(
      appBar: AppBar(
        title: Text(t.goals),
        actions: [
          IconButton(
            tooltip: t.createGoal,
            icon: const Icon(Icons.add),
            onPressed: create,
          ),
        ],
      ),
      body: state.hasError
          ? LoadFailed(onRetry: () => ref.invalidate(goalsProvider))
          : goals == null
          ? null
          : goals.isEmpty
          ? StateMessage(
              icon: Icons.flag_outlined,
              title: t.noGoals,
              body: t.goalsExplain,
              actionLabel: t.createGoal,
              onAction: create,
            )
          : PageBody(
              children: [
                Text(t.goalsExplain),
                const SizedBox(height: Space.sm),
                for (final g in goals)
                  if (!g.goal.isArchived) _GoalRow(status: g),
                if (goals.any((g) => g.goal.isArchived)) ...[
                  const SizedBox(height: Space.xl),
                  SectionTitle(t.archived),
                  for (final g in goals)
                    if (g.goal.isArchived) _GoalRow(status: g),
                ],
              ],
            ),
    );
  }
}

class _GoalFigures extends ConsumerWidget {
  const _GoalFigures({required this.status});

  final GoalStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final colors = PqColors.of(context);
    final currency = ref.watch(currencyProvider);
    final (:goal, :savedMinor) = status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressLine(
          value: savedMinor / goal.targetMinor,
          color: colors.income,
        ),
        const SizedBox(height: Space.xs),
        Text(
          t.savedOf(
            formatMinor(savedMinor, currency),
            formatMinor(goal.targetMinor, currency),
            percent(savedMinor, goal.targetMinor),
          ),
        ),
        if (savedMinor >= goal.targetMinor)
          Text(
            t.goalReached,
            style: Theme.of(
              context,
            ).textTheme.titleMedium!.copyWith(color: colors.income),
          )
        else if (goal.targetDate != null)
          Text(t.byDate(_date(goal.targetDate!))),
      ],
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.status});

  final GoalStatus status;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => context.push('/insights/goals/${status.goal.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              categoryIcon(status.goal.iconKey),
              color: PqColors.of(context).income,
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    status.goal.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: Space.sm),
                  _GoalFigures(status: status),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    final currency = ref.watch(currencyProvider);
    final state = ref.watch(goalProvider(id));
    final status = state.value;
    if (status == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.goal)),
        body: state.isLoading
            ? null
            : state.hasError
            ? LoadFailed(onRetry: () => ref.invalidate(goalProvider(id)))
            : StateMessage(
                icon: Icons.search_off,
                title: t.notFoundTitle,
                actionLabel: t.goBack,
                onAction: () =>
                    context.canPop() ? context.pop() : context.go('/insights'),
              ),
      );
    }
    final goal = status.goal;
    final entries = ref.watch(goalEntriesProvider(id)).value ?? <GoalEntry>[];
    final repository = ref.read(goalRepositoryProvider);

    Future<void> run(Future<void> Function() action) async {
      try {
        await action();
      } on Exception {
        if (context.mounted) showNotice(context, t.saveFailed);
      }
    }

    Future<void> delete() async {
      if (!await confirm(
        context,
        title: t.deleteGoalTitle(goal.title),
        body: t.deleteGoalBody,
        action: t.delete,
      )) {
        return;
      }
      await run(() async {
        if (context.mounted) context.pop();
        await repository.delete(id);
      });
    }

    void log(GoalDirection direction) => showFormSheet<void>(
      context,
      _LogForm(goalId: id, direction: direction),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.title),
        actions: [
          IconButton(
            tooltip: t.editGoal,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                showFormSheet<void>(context, _GoalForm(existing: goal)),
          ),
        ],
      ),
      body: PageBody(
        children: [
          _GoalFigures(status: status),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: () => log(GoalDirection.contribution),
            child: Text(t.logSavings),
          ),
          const SizedBox(height: Space.sm),
          OutlinedButton(
            onPressed: status.savedMinor == 0
                ? null
                : () => log(GoalDirection.withdrawal),
            child: Text(t.recordWithdrawal),
          ),
          const SizedBox(height: Space.sm),
          Text(
            t.goalsExplain,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.xl),
          if (entries.isNotEmpty) SectionTitle(t.history),
          for (final e in entries)
            () {
              final saved = e.direction == GoalDirection.contribution;
              return MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.sm),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: Space.md,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            saved ? t.savedLabel : t.withdrawnLabel,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            e.memo == null
                                ? _date(e.localDate)
                                : '${_date(e.localDate)} · ${e.memo}',
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        formatMinor(
                          saved ? e.amountMinor : -e.amountMinor,
                          currency,
                          plus: true,
                        ),
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: saved ? colors.income : colors.expense,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }(),
          const SizedBox(height: Space.xl),
          TextButton(
            onPressed: () => run(
              () => repository.setArchived(id, archived: !goal.isArchived),
            ),
            child: Text(goal.isArchived ? t.restore : t.archive),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            onPressed: delete,
            child: Text(t.delete),
          ),
        ],
      ),
    );
  }
}

/// A date button. [onClear] is offered only when the date is optional and set.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.day,
    required this.first,
    required this.last,
    required this.onPicked,
    this.onClear,
  });

  final String label;
  final DateTime? day;
  final DateTime first, last;
  final ValueChanged<DateTime> onPicked;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      OutlinedButton.icon(
        icon: const Icon(Icons.calendar_today, size: 18),
        label: Text(
          day == null
              ? label
              : '$label: ${DateFormat('d MMM y', 'en').format(day!)}',
        ),
        onPressed: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: day,
            firstDate: first,
            lastDate: last,
          );
          if (picked != null) onPicked(picked);
        },
      ),
      if (day != null && onClear != null)
        IconButton(
          tooltip: AppLocalizations.of(context).clearDate,
          icon: const Icon(Icons.close),
          onPressed: onClear,
        ),
    ],
  );
}

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm({this.existing});

  final Goal? existing;

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  late final _old = widget.existing;
  late final String _id = _old?.id ?? const Uuid().v4();
  late final _title = TextEditingController(text: _old?.title);
  late final _target = TextEditingController(
    text: _old == null ? '' : editMinor(_old.targetMinor),
  );
  late String _icon = _old?.iconKey ?? 'gift';
  late DateTime? _date = _old?.targetDate == null
      ? null
      : DateTime.parse(_old!.targetDate!);
  String? _titleError, _targetError;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final (minor, error) = readAmount(t, _target.text);
    final named = _title.text.trim().isNotEmpty;
    setState(() {
      _titleError = named ? null : t.categoryNameEmpty;
      _targetError = error;
      _saving = named && minor != null;
    });
    if (!_saving) return;
    try {
      await ref
          .read(goalRepositoryProvider)
          .save(
            id: _id,
            title: _title.text,
            targetMinor: minor!,
            iconKey: _icon,
            targetDate: _date,
          );
      if (mounted) Navigator.pop(context);
    } on Exception {
      if (mounted) setState(() => _targetError = t.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final now = DateTime.now();
    return SheetBody(
      title: _old == null ? t.createGoal : t.editGoal,
      children: [
        TextField(
          controller: _title,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: t.goalName,
            errorText: _titleError,
          ),
        ),
        const SizedBox(height: Space.sm),
        AmountField(
          controller: _target,
          label: t.goalTarget,
          currency: ref.watch(currencyProvider),
          error: _targetError,
        ),
        const SizedBox(height: Space.lg),
        _DateField(
          label: t.goalDate,
          day: _date,
          first: DateTime(2000),
          last: DateTime(now.year + 50),
          onPicked: (d) => setState(() => _date = d),
          onClear: () => setState(() => _date = null),
        ),
        const SizedBox(height: Space.lg),
        IconPicker(
          selected: _icon,
          onPicked: (key) => setState(() => _icon = key),
        ),
        const SizedBox(height: Space.lg),
        FilledButton(onPressed: _saving ? null : _save, child: Text(t.save)),
      ],
    );
  }
}

class _LogForm extends ConsumerStatefulWidget {
  const _LogForm({required this.goalId, required this.direction});

  final String goalId;
  final GoalDirection direction;

  @override
  ConsumerState<_LogForm> createState() => _LogFormState();
}

class _LogFormState extends ConsumerState<_LogForm> {
  final _id = const Uuid().v4();
  final _amount = TextEditingController();
  final _memo = TextEditingController();
  var _day = DateTime.now();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final (minor, error) = readAmount(t, _amount.text);
    setState(() {
      _error = error;
      _saving = minor != null;
    });
    if (minor == null) return;
    try {
      await ref
          .read(goalRepositoryProvider)
          .log(
            id: _id,
            goalId: widget.goalId,
            direction: widget.direction,
            amountMinor: minor,
            day: _day,
            memo: _memo.text,
          );
      if (mounted) Navigator.pop(context);
    } on NotEnoughSaved {
      if (mounted) setState(() => _error = t.notEnoughSaved);
    } on Exception {
      if (mounted) setState(() => _error = t.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final now = DateTime.now();
    return SheetBody(
      title: widget.direction == GoalDirection.contribution
          ? t.logSavings
          : t.recordWithdrawal,
      children: [
        AmountField(
          controller: _amount,
          label: t.amountLabel,
          currency: ref.watch(currencyProvider),
          error: _error,
        ),
        const SizedBox(height: Space.lg),
        _DateField(
          label: t.dateLabel,
          day: _day,
          first: DateTime(2000),
          last: DateTime(now.year + 1, 12, 31),
          onPicked: (d) => setState(() => _day = d),
        ),
        const SizedBox(height: Space.lg),
        TextField(
          controller: _memo,
          maxLength: 200,
          decoration: InputDecoration(labelText: t.notesLabel),
        ),
        const SizedBox(height: Space.sm),
        FilledButton(onPressed: _saving ? null : _save, child: Text(t.save)),
      ],
    );
  }
}
