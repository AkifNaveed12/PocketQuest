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

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

/// A settings-style row that opens another screen.
class NavRow extends StatelessWidget {
  const NavRow({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title),
    subtitle: value == null ? null : Text(value!),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

Future<T?> showFormSheet<T>(BuildContext context, Widget form) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => form,
    );

/// Scrolls and stays above the keyboard.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      Space.lg,
      0,
      Space.lg,
      Space.xl + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Space.lg),
        ...children,
      ],
    ),
  );
}

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.label,
    required this.currency,
    this.error,
  });

  final TextEditingController controller;
  final String label;
  final Currency currency;
  final String? error;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      prefixText: currency.prefix,
      errorText: error,
      errorMaxLines: 3,
    ),
  );
}

/// The typed amount, or the message to show under the field.
(int?, String?) readAmount(AppLocalizations t, String text) {
  try {
    return (parseMinor(text), null);
  } on AmountException catch (e) {
    return (null, amountMessage(t, e.error));
  }
}

/// A bar that stops at full, with the true figures written beside it by the caller.
class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: value.clamp(0, 1).toDouble(),
      minHeight: 8,
      borderRadius: BorderRadius.circular(4),
      color: color,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
  );
}

/// "42.5%", rounded down to one decimal, so 99.99% never reads as done.
String percent(int part, int whole) {
  final tenths = part * 1000 ~/ whole;
  return tenths % 10 == 0
      ? '${tenths ~/ 10}%'
      : '${tenths ~/ 10}.${tenths % 10}%';
}
