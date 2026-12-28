import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../quest/pip.dart';
import 'lock_controller.dart';

/// Sits above every screen and dialog. What is underneath stays alive but unseen, unread by
/// screen readers and out of reach.
class LockGate extends ConsumerWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(lockProvider);
    return ListenableBuilder(
      listenable: lock,
      builder: (context, _) {
        final hidden = lock.locked || lock.covered;
        return Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: hidden,
              child: ExcludeFocus(excluding: hidden, child: child),
            ),
            if (lock.locked)
              UnlockScreen(lock: lock)
            else if (lock.covered)
              const Material(child: Center(child: Pip(size: 96))),
          ],
        );
      },
    );
  }
}

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key, required this.lock});

  final LockController lock;

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  bool _unavailable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final result = await widget.lock.unlock(
      AppLocalizations.of(context).unlockReason,
    );
    // Any failure stays locked. There is no way round the phone's own check.
    if (mounted) {
      setState(() => _unavailable = result == AuthResult.unavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(
              children: [
                const Pip(size: 96),
                const SizedBox(height: Space.xl),
                Text(
                  t.lockedTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (_unavailable) ...[
                  const SizedBox(height: Space.sm),
                  Text(t.lockLost, textAlign: TextAlign.center),
                ],
                const SizedBox(height: Space.xl),
                FilledButton.icon(
                  onPressed: _unlock,
                  icon: const Icon(Icons.lock_open),
                  label: Text(t.unlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LockSettingsScreen extends ConsumerWidget {
  const LockSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final repository = ref.read(settingsRepositoryProvider);

    Future<void> save({bool? enabled, int? timeout}) async {
      // Turning it on proves the phone can unlock it. Changing it needs the same proof.
      final result = await ref.read(lockProvider).ask(t.unlockReason);
      if (!context.mounted) return;
      if (result != AuthResult.ok) {
        return showNotice(
          context,
          result == AuthResult.unavailable
              ? t.lockUnavailable
              : t.lockUnchanged,
        );
      }
      try {
        await repository.setLock(enabled: enabled, timeoutSeconds: timeout);
      } on Exception {
        if (context.mounted) showNotice(context, t.saveFailed);
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.appLock)),
      body: settings == null
          ? null
          : PageBody(
              children: [
                Text(t.lockIntro),
                const SizedBox(height: Space.lg),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.appLock),
                  value: settings.appLockEnabled,
                  onChanged: (on) => save(enabled: on),
                ),
                if (settings.appLockEnabled) ...[
                  const SizedBox(height: Space.lg),
                  SectionTitle(t.lockWhen),
                  RadioGroup<int>(
                    groupValue: settings.lockTimeoutSeconds,
                    onChanged: (s) => save(timeout: s),
                    child: Column(
                      children: [
                        for (final (seconds, label) in [
                          (0, t.lockAtOnce),
                          (60, t.lockAfterMinute),
                          (300, t.lockAfter5),
                        ])
                          RadioListTile(
                            contentPadding: EdgeInsets.zero,
                            value: seconds,
                            title: Text(label),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
