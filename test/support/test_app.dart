import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/app/app.dart';
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/core/money.dart';
import 'package:pocketquest/features/lock/lock_controller.dart';
import 'package:pocketquest/features/ledger/ledger_repository.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';

/// Lets real database work finish, then the frames it causes. Widget tests freeze time otherwise.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pumpAndSettle();
  }
}

/// Pumps the real app on an in-memory ledger. [ready] skips age, onboarding and setup.
Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  Brightness brightness = Brightness.light,
  String location = '/home',
  bool ready = true,
  bool? ageDone,
  Future<void> Function(LedgerRepository ledger)? seed,
  Future<void> Function(AppDatabase db)? setup,
  Authenticate? authenticate,
  Future<void> Function()? onErase,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  // Every case has its own separate in-memory ledger.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = (await tester.runAsync(() async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final settings = SettingsRepository(db);
    if (ageDone ?? ready) {
      await settings.setAgeBand(AgeBand.from15, DateTime.now());
    }
    if (ready) {
      await settings.saveProfile(
        name: '',
        currency: Currency.pkr,
        openingMinor: 0,
      );
    }
    await seed?.call(LedgerRepository(db));
    await setup?.call(db);
    return db;
  }))!;
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
  await tester.pumpWidget(
    PocketQuestApp(
      open: () async => db,
      erase: onErase ?? () async {},
      authenticate: authenticate ?? (_) async => AuthResult.unavailable,
      initialLocation: location,
    ),
  );
  final page = find.byType(AppBar);
  for (var i = 0; i < 20 && page.evaluate().isEmpty; i++) {
    await settle(tester);
  }
  await settle(tester);
  // A blank startup frame would pass every layout check, so refuse it here.
  expect(find.byType(Text), findsWidgets, reason: '$location rendered nothing');
  return db;
}

EntryDraft sampleEntry(
  String id, {
  EntryType type = EntryType.expense,
  int amount = 35025,
  String title = 'Lunch with friends',
  String note = '',
  DateTime? at,
}) => EntryDraft(
  id: id,
  type: type,
  amountMinor: amount,
  categoryId: type == EntryType.expense ? 'expense-food' : 'income-pocket',
  occurredAt: at ?? DateTime.now(),
  title: title,
  note: note,
);
