import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/money.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';

/// First-run setup, and the profile editor in Settings.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.existing, this.currencyLocked = false});

  final LedgerProfile? existing;
  final bool currencyLocked;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final _name = TextEditingController(text: widget.existing?.displayName);
  late final _opening = TextEditingController(
    text: switch (widget.existing?.openingMinor) {
      null || 0 => '',
      final minor => editMinor(minor),
    },
  );
  late var _currency = Currency.fromCode(
    widget.existing?.currencyCode ?? Currency.pkr.code,
  );
  String? _openingError;
  bool _saving = false;

  bool get _isSetup => widget.existing == null;

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final int opening;
    try {
      opening = _opening.text.trim().isEmpty
          ? 0
          : parseMinor(_opening.text, signed: true);
    } on AmountException catch (e) {
      setState(() => _openingError = amountMessage(t, e.error));
      return;
    }
    setState(() {
      _openingError = null;
      _saving = true;
    });
    try {
      await ref
          .read(settingsRepositoryProvider)
          .saveProfile(
            name: _name.text,
            currency: _currency,
            openingMinor: opening,
          );
      // After setup the router opens Home on its own.
      if (mounted && !_isSetup) {
        showNotice(context, t.changesSaved);
        Navigator.pop(context);
      }
    } on Exception {
      if (mounted) showNotice(context, t.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_isSetup ? t.setupTitle : t.profileTitle)),
      body: PageBody(
        children: [
          Text(t.setupPrivacy),
          const SizedBox(height: Space.xl),
          TextField(
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: t.nameLabel),
          ),
          const SizedBox(height: Space.sm),
          DropdownButtonFormField<Currency>(
            initialValue: _currency,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: t.currencyLabel,
              helperText: widget.currencyLocked ? t.currencyLocked : null,
              helperMaxLines: 5,
            ),
            items: [
              for (final c in Currency.values)
                DropdownMenuItem(
                  value: c,
                  child: Text(switch (c) {
                    Currency.pkr => t.currencyPkr,
                    Currency.usd => t.currencyUsd,
                    Currency.gbp => t.currencyGbp,
                    Currency.eur => t.currencyEur,
                  }),
                ),
            ],
            onChanged: widget.currencyLocked
                ? null
                : (c) => setState(() => _currency = c!),
          ),
          const SizedBox(height: Space.lg),
          TextField(
            controller: _opening,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(
              labelText: t.openingLabel,
              prefixText: _currency.prefix,
              helperText: _isSetup ? t.openingHelp : t.openingEditHelp,
              helperMaxLines: 5,
              errorText: _openingError,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_isSetup ? t.startButton : t.saveChanges),
          ),
        ],
      ),
    );
  }
}

/// Loads what the editor needs before showing it, so fields never change under the user.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final locked = ref.watch(_currencyLockedProvider);
    if (profile.hasError || locked.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: LoadFailed(
          onRetry: () {
            ref.invalidate(profileProvider);
            ref.invalidate(_currencyLockedProvider);
          },
        ),
      );
    }
    if (!profile.hasValue || !locked.hasValue) {
      return Scaffold(appBar: AppBar());
    }
    return ProfileScreen(
      existing: profile.value,
      currencyLocked: locked.requireValue,
    );
  }
}

final _currencyLockedProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(settingsRepositoryProvider).hasMoneyRecords(),
);
