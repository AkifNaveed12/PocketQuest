import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/state_message.dart';
import '../../l10n/app_localizations.dart';
import 'age_rules.dart';

/// Neutral by design: nothing preselected, no age mentioned, no consequence announced.
class AgeScreen extends ConsumerStatefulWidget {
  const AgeScreen({super.key});

  @override
  ConsumerState<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends ConsumerState<AgeScreen> {
  final _year = TextEditingController();
  int? _month;
  bool _invalid = false;

  @override
  void dispose() {
    _year.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final now = DateTime.now();
    final band = ageBandFor(
      year: int.tryParse(_year.text) ?? 0,
      month: _month ?? 0,
      now: now,
    );
    setState(() => _invalid = band == null);
    if (band == null) return;
    try {
      // The router moves on by itself when the stored band changes.
      await ref.read(settingsRepositoryProvider).setAgeBand(band, now);
    } on Exception {
      if (mounted) showNotice(context, AppLocalizations.of(context).saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final months = DateFormat.MMMM('en');
    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        children: [
          Semantics(
            header: true,
            child: Text(
              t.ageTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: Space.sm),
          Text(t.ageBody),
          const SizedBox(height: Space.xl),
          DropdownButtonFormField<int>(
            isExpanded: true,
            decoration: InputDecoration(labelText: t.ageMonth),
            items: [
              for (var m = 1; m <= 12; m++)
                DropdownMenuItem(
                  value: m,
                  child: Text(months.format(DateTime(2000, m))),
                ),
            ],
            onChanged: (m) => _month = m,
          ),
          const SizedBox(height: Space.lg),
          TextField(
            controller: _year,
            decoration: InputDecoration(
              labelText: t.ageYear,
              errorText: _invalid ? t.ageInvalid : null,
              errorMaxLines: 3,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            onSubmitted: (_) => _continue(),
          ),
          const SizedBox(height: Space.xl),
          FilledButton(onPressed: _continue, child: Text(t.continueLabel)),
        ],
      ),
    );
  }
}

class TooYoungScreen extends StatelessWidget {
  const TooYoungScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: StateMessage(
        icon: Icons.spa_outlined,
        title: t.tooYoungTitle,
        body: t.tooYoungBody,
      ),
    );
  }
}
