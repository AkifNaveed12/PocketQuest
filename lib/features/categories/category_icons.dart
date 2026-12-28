import 'package:flutter/material.dart';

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
