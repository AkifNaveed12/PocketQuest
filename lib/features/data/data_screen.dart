import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/calendar.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../insights/period_bar.dart';
import 'backup_crypto.dart';
import 'data_repository.dart';

const _minPassphrase = 8;

/// Android's own save dialog, so no storage permission is needed. False when the user backs out.
Future<bool> _saveFile(String name, String mimeType, Uint8List bytes) async =>
    await FilePicker.saveFile(
      fileName: name,
      mimeType: mimeType,
      bytes: bytes,
    ) !=
    null;

/// Null when the user backs out.
Future<Uint8List?> _openFile() async {
  final file = await FilePicker.pickFile();
  if (file == null) return null;
  final size = await file.length();
  if (size != null && size > maxBackupBytes) throw const BackupUnreadable();
  return file.readAsBytes();
}

class DataScreen extends ConsumerStatefulWidget {
  const DataScreen({super.key});

  @override
  ConsumerState<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends ConsumerState<DataScreen> {
  String? _busy;

  Future<void> _run(String label, Future<void> Function() work) async {
    final t = AppLocalizations.of(context);
    setState(() => _busy = label);
    try {
      await work();
    } on BackupUnreadable {
      if (mounted) showNotice(context, t.backupUnreadable);
    } on BackupLocked {
      if (mounted) showNotice(context, t.backupLocked);
    } on Exception {
      if (mounted) showNotice(context, t.fileFailed);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _exportCsv() async {
    final t = AppLocalizations.of(context);
    final now = DateTime.now();
    final choice = await showDialog<(Period?,)>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(t.exportCsv),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xl),
            child: Text(t.csvWarning),
          ),
          const SizedBox(height: Space.sm),
          for (final period in [
            null,
            Period.containing(PeriodKind.month, now),
            Period.containing(PeriodKind.year, now),
          ])
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.xl,
                vertical: Space.md,
              ),
              onPressed: () => Navigator.pop(context, (period,)),
              child: Text(
                period == null ? t.totalsAll : periodLabel(period),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
    if (choice == null) return;
    await _run(t.working, () async {
      final bytes = await ref
          .read(dataRepositoryProvider)
          .exportCsv(choice.$1, ref.read(currencyProvider));
      final saved = await _saveFile(
        'pocketquest-${dayKey(now)}.csv',
        'text/csv',
        bytes,
      );
      if (saved && mounted) showNotice(context, t.fileSaved);
    });
  }

  Future<void> _backup() async {
    final t = AppLocalizations.of(context);
    final passphrase = await showFormSheet<String>(
      context,
      const _PassphraseForm(creating: true),
    );
    if (passphrase == null) return;
    await _run(t.encrypting, () async {
      final bytes = await ref
          .read(dataRepositoryProvider)
          .createBackup(passphrase);
      final saved = await _saveFile(
        'pocketquest-${dayKey(DateTime.now())}.pqbackup',
        'application/octet-stream',
        bytes,
      );
      if (saved && mounted) showNotice(context, t.fileSaved);
    });
  }

  Future<void> _restore() async {
    final t = AppLocalizations.of(context);
    final repository = ref.read(dataRepositoryProvider);
    Uint8List? file;
    await _run(t.working, () async => file = await _openFile());
    if (file == null || !mounted) return;
    final passphrase = await showFormSheet<String>(
      context,
      const _PassphraseForm(creating: false),
    );
    if (passphrase == null) return;
    Backup? backup;
    await _run(
      t.checking,
      () async => backup = await repository.readBackup(file!, passphrase),
    );
    if (backup == null || !mounted) return;
    final b = backup!;
    final yes = await confirm(
      context,
      title: t.restoreTitle,
      body: t.restoreBody(
        DateFormat('d MMM y', 'en').format(b.createdAt.toLocal()),
        b.entries,
        b.budgets,
        b.goals,
      ),
      action: t.replaceRecords,
    );
    if (!yes) return;
    await _run(t.working, () async {
      await repository.restore(b);
      if (mounted) showNotice(context, t.restored);
    });
  }

  Future<void> _deleteAll() async {
    final t = AppLocalizations.of(context);
    if (!await confirm(
      context,
      title: t.deleteAllTitle,
      body: t.deleteAllBody,
      action: t.continueLabel,
    )) {
      return;
    }
    if (!mounted) return;
    final sure = await confirm(
      context,
      title: t.deleteAllSure,
      body: t.cannotUndo,
      action: t.deleteAll,
    );
    if (sure) await ref.read(eraseProvider)();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final idle = _busy == null;
    return Scaffold(
      appBar: AppBar(title: Text(t.yourData)),
      body: PageBody(
        children: [
          Text(t.dataIntro),
          const SizedBox(height: Space.lg),
          if (!idle) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: Space.xs),
            Semantics(liveRegion: true, child: Text(_busy!)),
            const SizedBox(height: Space.lg),
          ],
          SectionTitle(t.backupTitle),
          Text(t.backupBody),
          const SizedBox(height: Space.md),
          FilledButton.icon(
            onPressed: idle ? _backup : null,
            icon: const Icon(Icons.lock_outline),
            label: Text(t.createBackup),
          ),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            onPressed: idle ? _restore : null,
            icon: const Icon(Icons.restore),
            label: Text(t.restoreBackup),
          ),
          const SizedBox(height: Space.xxl),
          SectionTitle(t.spreadsheet),
          Text(t.csvWarning),
          const SizedBox(height: Space.md),
          OutlinedButton.icon(
            onPressed: idle ? _exportCsv : null,
            icon: const Icon(Icons.table_chart_outlined),
            label: Text(t.exportCsv),
          ),
          const SizedBox(height: Space.xxl),
          SectionTitle(t.deleteAll),
          Text(t.deleteAllHint),
          const SizedBox(height: Space.md),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(color: theme.colorScheme.error),
            ),
            onPressed: idle ? _deleteAll : null,
            icon: const Icon(Icons.delete_forever_outlined),
            label: Text(t.deleteAll),
          ),
        ],
      ),
    );
  }
}

class _PassphraseForm extends StatefulWidget {
  const _PassphraseForm({required this.creating});

  final bool creating;

  @override
  State<_PassphraseForm> createState() => _PassphraseFormState();
}

class _PassphraseFormState extends State<_PassphraseForm> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  bool _show = false;
  String? _firstError, _secondError;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _submit() {
    final t = AppLocalizations.of(context);
    final short = _first.text.length < (widget.creating ? _minPassphrase : 1);
    final differs = widget.creating && _first.text != _second.text;
    setState(() {
      _firstError = short
          ? widget.creating
                ? t.passphraseShort(_minPassphrase)
                : t.passphraseEmpty
          : null;
      _secondError = !short && differs ? t.passphraseDiffers : null;
    });
    if (!short && !differs) Navigator.pop(context, _first.text);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    TextField field(TextEditingController c, String label, String? error) =>
        TextField(
          controller: c,
          obscureText: !_show,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: label,
            errorText: error,
            errorMaxLines: 3,
          ),
        );
    return SheetBody(
      title: widget.creating ? t.createBackup : t.restoreBackup,
      children: [
        Text(widget.creating ? t.passphraseHelp : t.passphraseAsk),
        const SizedBox(height: Space.lg),
        field(_first, t.passphrase, _firstError),
        if (widget.creating) ...[
          const SizedBox(height: Space.lg),
          field(_second, t.passphraseAgain, _secondError),
        ],
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.showPassphrase),
          value: _show,
          onChanged: (v) => setState(() => _show = v!),
        ),
        FilledButton(onPressed: _submit, child: Text(t.continueLabel)),
      ],
    );
  }
}
