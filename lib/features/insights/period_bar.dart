import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/calendar.dart';
import '../../l10n/app_localizations.dart';

String periodLabel(Period p) {
  final last = p.end.subtract(const Duration(days: 1));
  return switch (p.kind) {
    PeriodKind.week =>
      '${DateFormat(p.start.month == last.month ? 'd' : 'd MMM', 'en').format(p.start)}'
          '–${DateFormat('d MMM y', 'en').format(last)}',
    PeriodKind.month => DateFormat('MMMM y', 'en').format(p.start),
    PeriodKind.year => '${p.start.year}',
  };
}

class PeriodBar extends StatelessWidget {
  const PeriodBar({super.key, required this.period, required this.onChanged});

  final Period period;
  final ValueChanged<Period> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: t.previousPeriod,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onChanged(period.previous),
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              periodLabel(period),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton(
          tooltip: t.nextPeriod,
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onChanged(period.next),
        ),
      ],
    );
  }
}
