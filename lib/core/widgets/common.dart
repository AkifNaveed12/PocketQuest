import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../money.dart';
import 'state_message.dart';

/// Scrolling page body that keeps forms at a readable width on tablets.
/// Builds everything at once, so an error above the visible part can still be scrolled to.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.maxWidth = 600});

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.sm,
            Space.lg,
            Space.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class LoadFailed extends StatelessWidget {
  const LoadFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return StateMessage(
      icon: Icons.error_outline,
      title: t.loadFailed,
      actionLabel: t.tryAgain,
      onAction: onRetry,
    );
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? body,
  required String action,
  String? cancel,
}) async {
  final t = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancel ?? t.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return yes ?? false;
}

void showNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

String amountMessage(AppLocalizations t, AmountError error) => switch (error) {
  AmountError.empty => t.amountEmpty,
  AmountError.invalid => t.amountInvalid,
  AmountError.notPositive => t.amountNotPositive,
  AmountError.tooManyDecimals => t.amountDecimals,
  AmountError.tooLarge => t.amountTooLarge,
};
