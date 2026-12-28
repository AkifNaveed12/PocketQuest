import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/database/tables.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = ref.watch(settingsProvider).value?.theme;
    String themeName(ThemeChoice c) => switch (c) {
      ThemeChoice.system => t.themeSystem,
      ThemeChoice.light => t.themeLight,
      ThemeChoice.dark => t.themeDark,
    };

    Future<void> pickTheme() async {
      final choice = await showDialog<ThemeChoice>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(t.appearance),
          children: [
            RadioGroup<ThemeChoice>(
              groupValue: theme,
              onChanged: (c) => Navigator.pop(context, c),
              child: Column(
                children: [
                  for (final c in ThemeChoice.values)
                    RadioListTile(value: c, title: Text(themeName(c))),
                ],
              ),
            ),
          ],
        ),
      );
      if (choice == null) return;
      try {
        await ref.read(settingsRepositoryProvider).setTheme(choice);
      } on Exception {
        if (context.mounted) showNotice(context, t.saveFailed);
      }
    }

    Widget row(
      IconData icon,
      String title,
      String? value,
      VoidCallback onTap,
    ) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: value == null ? null : Text(value),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );

    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: PageBody(
        children: [
          row(
            Icons.person_outline,
            t.profileTitle,
            t.profileRow,
            () => context.push('/settings/profile'),
          ),
          const Divider(),
          row(
            Icons.brightness_6_outlined,
            t.appearance,
            theme == null ? null : themeName(theme),
            pickTheme,
          ),
          const Divider(),
          row(
            Icons.category_outlined,
            t.categories,
            null,
            () => context.push('/settings/categories'),
          ),
          const Divider(),
          row(
            Icons.no_accounts_outlined,
            t.account,
            t.accountUnavailable,
            () => context.push('/settings/account/login'),
          ),
        ],
      ),
    );
  }
}
