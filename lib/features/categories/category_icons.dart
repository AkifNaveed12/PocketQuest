import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';

/// Approved built-in icons. Keys are stored in the database, so never rename one.
const categoryIcons = <String, IconData>{
  'food': Icons.restaurant,
  'transport': Icons.directions_bus,
  'education': Icons.school,
  'shopping': Icons.shopping_bag,
  'bills': Icons.receipt,
  'entertainment': Icons.movie,
  'health': Icons.medical_services,
  'pocket': Icons.wallet,
  'salary': Icons.work,
  'freelance': Icons.laptop,
  'gift': Icons.card_giftcard,
  'refund': Icons.replay,
  'home': Icons.home,
  'phone': Icons.smartphone,
  'sport': Icons.sports_soccer,
  'travel': Icons.flight,
  'pets': Icons.pets,
  'coffee': Icons.local_cafe,
  'other': Icons.more_horiz,
};

IconData categoryIcon(String key) => categoryIcons[key] ?? Icons.more_horiz;

class IconPicker extends StatelessWidget {
  const IconPicker({super.key, required this.selected, required this.onPicked});

  final String selected;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).icon,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: Space.sm),
        Wrap(
          children: [
            for (final MapEntry(:key, value: icon) in categoryIcons.entries)
              IconButton(
                tooltip: key,
                isSelected: key == selected,
                style: key != selected
                    ? null
                    : IconButton.styleFrom(
                        backgroundColor: scheme.primaryContainer,
                        side: BorderSide(color: scheme.primary, width: 2),
                      ),
                icon: Icon(icon),
                onPressed: () => onPicked(key),
              ),
          ],
        ),
      ],
    );
  }
}
