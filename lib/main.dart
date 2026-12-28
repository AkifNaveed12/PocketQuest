import 'package:flutter/material.dart';

void main() => runApp(const PocketQuestApp());

/// Build shell only. The design system, router and screens arrive in phase P1.
class PocketQuestApp extends StatelessWidget {
  const PocketQuestApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'PocketQuest',
    home: Scaffold(body: Center(child: Text('PocketQuest'))),
  );
}
