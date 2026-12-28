import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';

enum AccountScreenKind { logIn, signUp, forgotPassword }

/// Inactive in V1. Every field and submit button is disabled and nothing holds typed text,
/// so no credential can be entered, stored or sent.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.kind});

  final AccountScreenKind kind;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readable = theme.colorScheme.onSurfaceVariant;
    final (title, fields, submit) = switch (kind) {
      AccountScreenKind.logIn => (t.logIn, [t.email, t.password], t.logIn),
      AccountScreenKind.signUp => (
        t.signUp,
        [t.email, t.password, t.confirmPassword],
        t.createAccount,
      ),
      AccountScreenKind.forgotPassword => (
        t.forgotPassword,
        [t.email],
        t.sendResetLink,
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PageBody(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.primary),
                  const SizedBox(width: Space.md),
                  Expanded(child: Text(t.accountNotice)),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.xl),
          for (final label in fields) ...[
            TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(color: readable),
              ),
            ),
            const SizedBox(height: Space.lg),
          ],
          FilledButton(
            style: FilledButton.styleFrom(
              disabledForegroundColor: readable,
              disabledBackgroundColor:
                  theme.colorScheme.surfaceContainerHighest,
            ),
            onPressed: null,
            child: Text(submit),
          ),
          if (kind == AccountScreenKind.logIn) ...[
            const SizedBox(height: Space.sm),
            TextButton(
              onPressed: () => context.push('/settings/account/sign-up'),
              child: Text(t.signUp),
            ),
            TextButton(
              onPressed: () =>
                  context.push('/settings/account/forgot-password'),
              child: Text(t.forgotPassword),
            ),
          ],
          const SizedBox(height: Space.xl),
          OutlinedButton(
            onPressed: () => Navigator.of(
              context,
            ).popUntil((r) => r.isFirst || r.settings.name == 'settings'),
            child: Text(t.backToSettings),
          ),
        ],
      ),
    );
  }
}
