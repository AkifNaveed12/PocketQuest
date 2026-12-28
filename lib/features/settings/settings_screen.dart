import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/database/tables.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../about/about_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final theme = settings?.theme;
    final version = ref.watch(versionProvider).value;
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

    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: PageBody(
        children: [
          NavRow(
            icon: Icons.person_outline,
            title: t.profileTitle,
            value: t.profileRow,
            onTap: () => context.push('/settings/profile'),
          ),
          const Divider(),
          NavRow(
            icon: Icons.brightness_6_outlined,
            title: t.appearance,
            value: theme == null ? null : themeName(theme),
            onTap: pickTheme,
          ),
          const Divider(),
          NavRow(
            icon: Icons.category_outlined,
            title: t.categories,
            value: null,
            onTap: () => context.push('/settings/categories'),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.spa_outlined),
            title: Text(t.showPip),
            subtitle: Text(t.showPipHint),
            value: settings?.companionVisible ?? true,
            onChanged: (on) async {
              try {
                await ref
                    .read(settingsRepositoryProvider)
                    .setCompanionVisible(on);
              } on Exception {
                if (context.mounted) showNotice(context, t.saveFailed);
              }
            },
          ),
          const Divider(),
          NavRow(
            icon: Icons.lock_outline,
            title: t.appLock,
            value: settings == null
                ? null
                : settings.appLockEnabled
                ? t.lockOn
                : t.lockOff,
            onTap: () => context.push('/settings/lock'),
          ),
          const Divider(),
          NavRow(
            icon: Icons.folder_outlined,
            title: t.yourData,
            value: t.dataRow,
            onTap: () => context.push('/settings/data'),
          ),
          const Divider(),
          NavRow(
            icon: Icons.privacy_tip_outlined,
            title: t.about,
            value: version == null ? null : t.version(version),
            onTap: () => context.push('/settings/about'),
          ),
          const Divider(),
          NavRow(
            icon: Icons.no_accounts_outlined,
            title: t.account,
            value: t.accountUnavailable,
            onTap: () => context.push('/settings/account/login'),
          ),
        ],
      ),
    );
  }
}
