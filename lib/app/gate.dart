import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/database/app_database.dart';
import '../core/database/tables.dart';
import '../features/age/age_rules.dart';
import '../features/settings/settings_repository.dart';

/// Decides whether the age screen or setup must come first. The router listens to it.
class AppGate extends ChangeNotifier {
  AppGate._(this.settings);

  static Future<AppGate> load(SettingsRepository repository) async {
    final gate = AppGate._(await repository.watchSettings().first);
    gate._subscription = repository.watchSettings().listen((s) {
      gate.settings = s;
      gate.notifyListeners();
    });
    return gate;
  }

  Setting settings;
  StreamSubscription<Setting>? _subscription;

  static const _setupPaths = {'/onboarding', '/setup'};

  String? redirect(String path) {
    if (needsAgeScreen(
      settings.ageBand,
      settings.ageBandSetOn,
      DateTime.now(),
    )) {
      return path == '/age' ? null : '/age';
    }
    if (settings.ageBand == AgeBand.under15) {
      return path == '/too-young' ? null : '/too-young';
    }
    if (!settings.onboardingDone) {
      return _setupPaths.contains(path) ? null : '/onboarding';
    }
    return path == '/age' || path == '/too-young' || _setupPaths.contains(path)
        ? '/home'
        : null;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
