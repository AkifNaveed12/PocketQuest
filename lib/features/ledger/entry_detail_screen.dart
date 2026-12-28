import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/database/tables.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import 'entry_editor_screen.dart' show EntryGone;
import 'entry_tile.dart';

class EntryDetailScreen extends ConsumerWidget {
  const EntryDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    final currency = ref.watch(currencyProvider);
    final row = ref.watch(entryProvider(id));
    final value = row.value;
    if (value == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.entryTitle)),
        body: row.isLoading
            ? null
            : row.hasError
            ? LoadFailed(onRetry: () => ref.invalidate(entryProvider(id)))
            : const EntryGone(),
      );
    }
    final (:entry, :category) = value;
    final expense = entry.type == EntryType.expense;
    final title = entry.title.isEmpty ? category.name : entry.title;
    final amount = entry.signedAmount(currency);

    Future<void> delete() async {
      final yes = await confirm(
        context,
        title: expense ? t.deleteExpenseTitle : t.deleteIncomeTitle,
        body: t.deleteBody(title, amount),
        action: t.delete,
      );
      if (!yes || !context.mounted) return;
      final router = GoRouter.of(context);
      try {
        final repository = ref.read(ledgerRepositoryProvider);
        await repository.deleteEntry(id);
        if (!context.mounted) return;
        showNotice(context, t.deleted);
        router.canPop() ? router.pop() : router.go('/ledger');
      } on Exception {
        if (context.mounted) showNotice(context, t.saveFailed);
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.entryTitle)),
      body: PageBody(
        children: [
          Row(
            children: [
              CategoryBadge(iconKey: category.iconKey, type: entry.type),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(
                  '${expense ? t.expense : t.income} · ${category.name}',
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.lg),
          Text(
            amount,
            style: theme.textTheme.displaySmall!.copyWith(
              color: expense ? colors.expense : colors.income,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: Space.xs),
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: Space.xs),
          Text(
            '${DateFormat.yMMMMEEEEd('en').format(entry.recordedAt)}, '
            '${DateFormat.jm('en').format(entry.recordedAt)}',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (entry.note != null) ...[
            const SizedBox(height: Space.xl),
            Text(t.notes, style: theme.textTheme.titleMedium),
            const SizedBox(height: Space.xs),
            SelectableText(entry.note!),
          ],
          const SizedBox(height: Space.xxl),
          FilledButton.icon(
            onPressed: () => context.push('/transactions/$id/edit'),
            icon: const Icon(Icons.edit_outlined),
            label: Text(t.edit),
          ),
          const SizedBox(height: Space.sm),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            onPressed: delete,
            icon: const Icon(Icons.delete_outline),
            label: Text(t.delete),
          ),
        ],
      ),
    );
  }
}
