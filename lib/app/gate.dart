import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/database/app_database.dart';
import '../features/age/age_rules.dart';
import '../features/settings/settings_repository.dart';

/// Decides whether the age screen or setup must come first. The router listens to it.
class AppGate extends ChangeNotifier {
  AppGate._(this._settings);

  static Future<AppGate> load(SettingsRepository repository) async {
    final gate = AppGate._(await repository.watchSettings().first);
    gate._subscription = repository.watchSettings().listen((s) {
      gate._settings = s;
      gate.notifyListeners();
    });
    return gate;
  }

  Setting _settings;
  StreamSubscription<Setting>? _subscription;

  static const _setupPaths = {'/onboarding', '/setup'};

  String? redirect(String path) {
    if (needsAgeScreen(
      _settings.ageBand,
      _settings.ageBandSetOn,
      DateTime.now(),
    )) {
      return path == '/age' ? null : '/age';
    }
    if (!_settings.onboardingDone) {
      return _setupPaths.contains(path) ? null : '/onboarding';
    }
    return path == '/age' || _setupPaths.contains(path) ? '/home' : null;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
