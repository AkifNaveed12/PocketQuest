import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/entry_tile.dart';
import '../ledger/ledger_repository.dart';
import 'category_icons.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  var _type = EntryType.expense;

  void _edit([Category? category]) => showFormSheet<void>(
    context,
    _CategoryForm(type: _type, existing: category),
  );

  Future<void> _setArchived(Category c, bool archived) async {
    final t = AppLocalizations.of(context);
    if (archived) {
      final yes = await confirm(
        context,
        title: t.archiveTitle(c.name),
        body: t.archiveBody,
        action: t.archive,
      );
      if (!yes) return;
    }
    try {
      await ref
          .read(ledgerRepositoryProvider)
          .setArchived(c.id, archived: archived);
    } on Exception {
      if (mounted) showNotice(context, t.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);
    final ofType = [
      for (final c in categories.value ?? <Category>[])
        if (c.type == _type) c,
    ];
    final archived = ofType.where((c) => c.isArchived).toList();

    Widget tile(Category c) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CategoryBadge(iconKey: c.iconKey, type: c.type),
      title: Text(c.name),
      onTap: () => _edit(c),
      trailing: MenuAnchor(
        menuChildren: [
          MenuItemButton(onPressed: () => _edit(c), child: Text(t.edit)),
          MenuItemButton(
            onPressed: () => _setArchived(c, !c.isArchived),
            child: Text(c.isArchived ? t.restore : t.archive),
          ),
        ],
        builder: (_, menu, _) => IconButton(
          tooltip: t.moreFor(c.name),
          icon: const Icon(Icons.more_vert),
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(t.categories),
        actions: [
          IconButton(
            tooltip: t.addCategory,
            icon: const Icon(Icons.add),
            onPressed: _edit,
          ),
        ],
      ),
      body: categories.hasError
          ? LoadFailed(onRetry: () => ref.invalidate(categoriesProvider))
          : PageBody(
              children: [
                SegmentedButton<EntryType>(
                  segments: [
                    ButtonSegment(
                      value: EntryType.expense,
                      label: Text(t.expense),
                    ),
                    ButtonSegment(
                      value: EntryType.income,
                      label: Text(t.income),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() => _type = s.first),
                ),
                const SizedBox(height: Space.lg),
                for (final c in ofType)
                  if (!c.isArchived) tile(c),
                if (archived.isNotEmpty) ...[
                  const SizedBox(height: Space.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      t.archived,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final c in archived) tile(c),
                ],
              ],
            ),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({required this.type, this.existing});

  final EntryType type;
  final Category? existing;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final String _id = widget.existing?.id ?? const Uuid().v4();
  late String _icon = widget.existing?.iconKey ?? 'other';
  String? _error;
  bool _canRestore = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<bool> Function() action) async {
    final t = AppLocalizations.of(context);
    try {
      if (await action() && mounted) Navigator.pop(context);
    } on Exception {
      if (mounted) setState(() => _error = t.saveFailed);
    }
  }

  Future<bool> _save() async {
    final t = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _error = t.categoryNameEmpty);
      return false;
    }
    final result = await ref
        .read(ledgerRepositoryProvider)
        .saveCategory(
          id: _id,
          type: widget.type,
          name: _name.text,
          iconKey: _icon,
        );
    if (!mounted) return false;
    setState(() {
      _canRestore =
          result == CategorySaveResult.archivedDuplicate &&
          widget.existing == null;
      _error = switch (result) {
        CategorySaveResult.saved => null,
        CategorySaveResult.duplicate => t.categoryDuplicate,
        CategorySaveResult.archivedDuplicate => t.categoryArchivedDuplicate,
      };
    });
    return result == CategorySaveResult.saved;
  }

  Future<bool> _restore() async {
    await ref
        .read(ledgerRepositoryProvider)
        .restoreByName(widget.type, _name.text);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SheetBody(
      title: widget.existing == null ? t.addCategory : t.editCategory,
      children: [
        TextField(
          controller: _name,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: t.categoryName,
            errorText: _error,
            errorMaxLines: 3,
          ),
        ),
        if (_canRestore)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => _run(_restore),
              child: Text(t.restoreIt),
            ),
          ),
        IconPicker(
          selected: _icon,
          onPicked: (key) => setState(() => _icon = key),
        ),
        const SizedBox(height: Space.lg),
        FilledButton(onPressed: () => _run(_save), child: Text(t.save)),
      ],
    );
  }
}
