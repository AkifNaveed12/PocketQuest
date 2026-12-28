import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/money.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/state_message.dart';
import '../../l10n/app_localizations.dart';
import '../categories/category_icons.dart';
import '../quest/quest_rules.dart';
import 'entry_tile.dart';
import 'ledger_repository.dart';

/// Adds an expense or income, or edits [existing].
class EntryEditorScreen extends ConsumerStatefulWidget {
  const EntryEditorScreen({
    super.key,
    this.type = EntryType.expense,
    this.existing,
  });

  final EntryType type;
  final Entry? existing;

  @override
  ConsumerState<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends ConsumerState<EntryEditorScreen> {
  late final Entry? _old = widget.existing;
  late final String _id = _old?.id ?? const Uuid().v4();
  late EntryType _type = _old?.type ?? widget.type;
  late String? _categoryId = _old?.categoryId;
  late DateTime _when = _localClock(_old?.recordedAt ?? DateTime.now());
  late final _amount = TextEditingController(
    text: _old == null ? '' : editMinor(_old.amountMinor),
  );
  late final _title = TextEditingController(text: _old?.title);
  late final _note = TextEditingController(text: _old?.note);
  late final _initial = _snapshot();

  final _amountFocus = FocusNode();
  final _categoryKey = GlobalKey();
  AmountError? _amountError;
  bool _categoryMissing = false;
  bool _saving = false;
  bool _done = false;

  static DateTime _localClock(DateTime d) =>
      DateTime(d.year, d.month, d.day, d.hour, d.minute);

  Object _snapshot() =>
      (_type, _categoryId, _when, _amount.text, _title.text, _note.text);

  bool get _dirty => !_done && _snapshot() != _initial;

  @override
  void initState() {
    super.initState();
    _initial; // capture before the user can type
    for (final c in [_amount, _title, _note]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    _note.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    int? minor;
    AmountError? error;
    try {
      minor = parseMinor(_amount.text);
    } on AmountException catch (e) {
      error = e.error;
    }
    setState(() {
      _amountError = error;
      _categoryMissing = _categoryId == null;
    });
    if (minor == null) return _amountFocus.requestFocus();
    if (_categoryId == null) {
      final heading = _categoryKey.currentContext;
      if (heading != null) await Scrollable.ensureVisible(heading);
      return;
    }

    final t = AppLocalizations.of(context);
    final ledger = ref.read(ledgerRepositoryProvider);
    // An unchanged time keeps the original moment, even after travelling.
    final sameTime = _old != null && _when == _localClock(_old.recordedAt);
    final draft = EntryDraft(
      id: _id,
      type: _type,
      amountMinor: minor,
      categoryId: _categoryId!,
      occurredAt: _when,
      title: _title.text,
      note: _note.text,
    );
    setState(() => _saving = true);
    try {
      var earned = false;
      if (_old == null) {
        earned = await ledger.addEntry(draft);
      } else {
        await ledger.updateEntry(draft, keepTime: sameTime);
      }
      if (!mounted) return;
      setState(() => _done = true);
      showNotice(context, switch ((_old, _type)) {
        (null, EntryType.expense) =>
          earned ? t.expenseSavedXp(dailyRecordPoints) : t.expenseSaved,
        (null, EntryType.income) =>
          earned ? t.incomeSavedXp(dailyRecordPoints) : t.incomeSaved,
        _ => t.changesSaved,
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pop();
      });
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      showNotice(context, t.saveFailed);
    }
  }

  Future<void> _leave() async {
    final t = AppLocalizations.of(context);
    final discard = await confirm(
      context,
      title: t.discardTitle,
      action: t.discard,
      cancel: t.keepEditing,
    );
    if (!discard || !mounted) return;
    setState(() => _done = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  Future<void> _pickDate() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
    );
    if (day == null) return;
    setState(
      () => _when = DateTime(
        day.year,
        day.month,
        day.day,
        _when.hour,
        _when.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (time == null) return;
    setState(
      () => _when = DateTime(
        _when.year,
        _when.month,
        _when.day,
        time.hour,
        time.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? <Category>[])
        // An archived category stays available only on the entry that already uses it.
        if (c.type == _type && (!c.isArchived || c.id == _old?.categoryId)) c,
    ];
    final expense = _type == EntryType.expense;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _old != null
                ? t.editEntry
                : expense
                ? t.addExpense
                : t.addIncome,
          ),
        ),
        body: PageBody(
          children: [
            SegmentedButton<EntryType>(
              segments: [
                ButtonSegment(value: EntryType.expense, label: Text(t.expense)),
                ButtonSegment(value: EntryType.income, label: Text(t.income)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                // Categories belong to one type, so the choice cannot carry over.
                _categoryId = _old?.type == _type ? _old?.categoryId : null;
              }),
            ),
            const SizedBox(height: Space.xl),
            TextField(
              controller: _amount,
              focusNode: _amountFocus,
              autofocus: _old == null,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              style: theme.textTheme.displaySmall!.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                labelText: t.amountLabel,
                prefixText: currency.prefix,
                errorText: _amountError == null
                    ? null
                    : amountMessage(t, _amountError!),
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: Space.xl),
            Semantics(
              key: _categoryKey,
              header: true,
              child: Text(t.category, style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              children: [
                for (final c in categories)
                  ChoiceChip(
                    avatar: Icon(categoryIcon(c.iconKey), size: 18),
                    showCheckmark: false,
                    // An outline too, so the choice does not rely on a tint.
                    side: c.id == _categoryId
                        ? BorderSide(color: theme.colorScheme.primary, width: 2)
                        : null,
                    label: Text(c.name),
                    selected: c.id == _categoryId,
                    onSelected: (_) => setState(() {
                      _categoryId = c.id;
                      _categoryMissing = false;
                    }),
                  ),
              ],
            ),
            if (_categoryMissing)
              Semantics(
                liveRegion: true,
                child: Text(
                  t.chooseCategory,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: Space.lg),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(
                    DateFormat('EEE, d MMM y', 'en').format(_when),
                    semanticsLabel:
                        '${t.dateLabel}: ${DateFormat.yMMMMEEEEd('en').format(_when)}',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(
                    DateFormat.jm('en').format(_when),
                    semanticsLabel:
                        '${t.timeLabel}: ${DateFormat.jm('en').format(_when)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.xl),
            TextField(
              controller: _title,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: t.descriptionLabel),
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: _note,
              maxLength: 2000,
              minLines: 3,
              maxLines: null,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: t.notesLabel,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Space.lg),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _old != null
                    ? t.saveChanges
                    : expense
                    ? t.saveExpense
                    : t.saveIncome,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loads the entry once, then hands it to the editor.
class EditEntryScreen extends ConsumerWidget {
  const EditEntryScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref.watch(entryProvider(id));
    if (row.value case (:final entry, category: _)) {
      return EntryEditorScreen(existing: entry);
    }
    return Scaffold(
      appBar: AppBar(),
      body: row.isLoading
          ? null
          : row.hasError
          ? LoadFailed(onRetry: () => ref.invalidate(entryProvider(id)))
          : const EntryGone(),
    );
  }
}

class EntryGone extends StatelessWidget {
  const EntryGone({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return StateMessage(
      icon: Icons.search_off,
      title: t.entryGone,
      actionLabel: t.backToLedger,
      onAction: () => context.go('/ledger'),
    );
  }
}
