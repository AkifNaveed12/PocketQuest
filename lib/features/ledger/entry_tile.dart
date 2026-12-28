import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/money.dart';
import '../../l10n/app_localizations.dart';
import '../categories/category_icons.dart';
import 'ledger_repository.dart';

extension EntryDisplay on Entry {
  /// The moment as it read on the clock where it was recorded.
  DateTime get recordedAt => DateTime.fromMillisecondsSinceEpoch(
    occurredAtUtc,
    isUtc: true,
  ).add(Duration(minutes: utcOffsetMin));

  String signedAmount(Currency currency) => formatMinor(
    type == EntryType.expense ? -amountMinor : amountMinor,
    currency,
    plus: true,
  );
}

String dayLabel(AppLocalizations t, String day, DateTime now) {
  if (day == dayKey(now)) return t.today;
  if (day == dayKey(DateTime(now.year, now.month, now.day - 1))) {
    return t.yesterday;
  }
  return DateFormat('EEE, d MMM y', 'en').format(parseDay(day));
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.iconKey, required this.type});

  final String iconKey;
  final EntryType type;

  @override
  Widget build(BuildContext context) {
    final colors = PqColors.of(context);
    final expense = type == EntryType.expense;
    return CircleAvatar(
      backgroundColor: expense
          ? colors.expenseContainer
          : colors.incomeContainer,
      foregroundColor: expense ? colors.expense : colors.income,
      child: Icon(categoryIcon(iconKey), size: 20),
    );
  }
}

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.row, required this.currency});

  final LedgerRow row;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    final (:entry, :category) = row;
    final expense = entry.type == EntryType.expense;
    final title = entry.title.isEmpty ? category.name : entry.title;
    final kind = expense ? t.expense : t.income;
    final amount = Text(
      entry.signedAmount(currency),
      style: theme.textTheme.titleMedium!.copyWith(
        color: expense ? colors.expense : colors.income,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '$kind · ${category.name} · ${DateFormat.jm('en').format(entry.recordedAt)}',
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    // With large text the amount moves under the title instead of squeezing it.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return MergeSemantics(
      child: InkWell(
        onTap: () => context.push('/transactions/${entry.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.md),
          child: Row(
            children: [
              CategoryBadge(iconKey: category.iconKey, type: entry.type),
              const SizedBox(width: Space.md),
              Expanded(
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [text, amount],
                      )
                    : text,
              ),
              if (!stacked) ...[
                const SizedBox(width: Space.sm),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                  ),
                  child: amount,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
