import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../quest/pip.dart';

const _repository = 'https://github.com/AkifNaveed12/PocketQuest';
const privacyUrl = '$_repository/blob/main/PRIVACY.md';
const supportUrl = '$_repository/issues';

final versionProvider = FutureProvider((_) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

/// The same file the public link shows, bundled so it can be read offline.
final _policyProvider = FutureProvider(
  (_) => rootBundle.loadString('PRIVACY.md'),
);

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final version = ref.watch(versionProvider).value;
    final policy = ref.watch(_policyProvider).value;

    Future<void> open(String url) async {
      var opened = false;
      try {
        opened = await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
      } on PlatformException {
        // Reported below, the same as a phone with no browser.
      }
      if (!opened && context.mounted) showNotice(context, t.linkFailed);
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.about)),
      body: PageBody(
        children: [
          Row(
            children: [
              const Pip(size: 64),
              const SizedBox(width: Space.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.appTitle, style: theme.textTheme.headlineSmall),
                    if (version != null) Text(t.version(version)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.lg),
          Text(t.aboutBody),
          const SizedBox(height: Space.lg),
          NavRow(
            icon: Icons.open_in_new,
            title: t.policyOnline,
            onTap: () => open(privacyUrl),
          ),
          const Divider(),
          NavRow(
            icon: Icons.help_outline,
            title: t.support,
            value: t.supportHint,
            onTap: () => open(supportUrl),
          ),
          const Divider(),
          NavRow(
            icon: Icons.article_outlined,
            title: t.licences,
            onTap: () => showLicensePage(
              context: context,
              applicationName: t.appTitle,
              applicationVersion: version,
            ),
          ),
          const Divider(),
          for (final block in (policy ?? '').split(RegExp(r'\r?\n\r?\n')))
            if (block.startsWith('#'))
              Padding(
                padding: const EdgeInsets.only(top: Space.xl),
                child: SectionTitle(block.replaceFirst(RegExp('^#+ '), '')),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: Text(block.trim()),
              ),
        ],
      ),
    );
  }
}
