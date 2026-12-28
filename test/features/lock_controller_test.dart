import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/app/gate.dart';
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/features/lock/lock_controller.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';

// The order Android and Flutter report them, both ways.
const _leave = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
];
const _return = [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppGate gate;
  late LockController lock;
  late DateTime now;
  late Completer<AuthResult> prompt;

  Future<void> start(int timeoutSeconds) async {
    now = DateTime(2026, 12, 28, 9);
    db = AppDatabase(NativeDatabase.memory());
    final settings = SettingsRepository(db);
    await settings.setLock(enabled: true, timeoutSeconds: timeoutSeconds);
    gate = await AppGate.load(settings);
    lock = LockController(
      gate,
      (_) => (prompt = Completer()).future,
      now: () => now,
    );
    final unlocking = lock.unlock('');
    prompt.complete(AuthResult.ok);
    await unlocking;
    expect(lock.locked, isFalse);
  }

  tearDown(() async {
    lock.dispose();
    gate.dispose();
    await db.close();
  });

  void go(List<AppLifecycleState> states) =>
      states.forEach(lock.didChangeAppLifecycleState);

  test('T-17: locks once the chosen time away has passed', () async {
    await start(60);
    go(_leave);
    now = now.add(const Duration(seconds: 59));
    go(_return);
    expect(lock.locked, isFalse);
    go(_leave);
    now = now.add(const Duration(seconds: 60));
    go(_return);
    expect(lock.locked, isTrue);
  });

  test('T-17: a half return does not restart the time away', () async {
    await start(60);
    go(_leave);
    now = now.add(const Duration(seconds: 60));
    go([AppLifecycleState.hidden, AppLifecycleState.inactive]);
    go([AppLifecycleState.hidden, AppLifecycleState.paused]);
    go(_return);
    expect(lock.locked, isTrue);
  });

  test('T-17: a clock moved backwards locks', () async {
    await start(300);
    go(_leave);
    now = now.subtract(const Duration(days: 1));
    go(_return);
    expect(lock.locked, isTrue);
  });

  test('T-17: time away during a prompt counts unless it succeeds', () async {
    for (final (result, locked) in [
      (AuthResult.ok, false),
      (AuthResult.cancelled, true),
    ]) {
      await start(0);
      final asking = lock.ask('');
      go(_leave);
      now = now.add(const Duration(hours: 1));
      go(_return);
      prompt.complete(result);
      await asking;
      expect(lock.locked, locked, reason: '$result');
    }
  });

  test(
    'T-17: unlocking behind a full-screen prompt does not lock again',
    () async {
      await start(0);
      go(_leave);
      go(_return);
      expect(lock.locked, isTrue);
      final unlocking = lock.unlock('');
      go(_leave);
      prompt.complete(AuthResult.ok); // before Android reports the return
      await unlocking;
      go(_return);
      expect(lock.locked, isFalse);
    },
  );
}
