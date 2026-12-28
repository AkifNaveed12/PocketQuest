import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/gate.dart';

enum AuthResult { ok, cancelled, unavailable }

typedef Authenticate = Future<AuthResult> Function(String reason);

/// Asks Android for fingerprint, face, PIN, pattern or password. PocketQuest never sees it.
Future<AuthResult> authenticateWithDevice(String reason) async {
  final auth = LocalAuthentication();
  try {
    if (!await auth.isDeviceSupported()) return AuthResult.unavailable;
    return await auth.authenticate(
          localizedReason: reason,
          persistAcrossBackgrounding: true,
        )
        ? AuthResult.ok
        : AuthResult.cancelled;
  } on LocalAuthException catch (e) {
    return switch (e.code) {
      LocalAuthExceptionCode.noCredentialsSet ||
      LocalAuthExceptionCode.uiUnavailable => AuthResult.unavailable,
      _ => AuthResult.cancelled,
    };
  }
}

/// Locks on cold start, and on return once the chosen time has passed.
class LockController extends ChangeNotifier with WidgetsBindingObserver {
  LockController(this._gate, this._authenticate)
    : locked = _gate.settings.appLockEnabled {
    WidgetsBinding.instance.addObserver(this);
  }

  final AppGate _gate;
  final Authenticate _authenticate;

  bool locked;

  /// Hides records from the recent apps screen while the app is not in front.
  bool covered = false;
  bool _asking = false;
  DateTime? _leftAt;

  /// Every system prompt goes through here, because the prompt itself backgrounds the app.
  Future<AuthResult> ask(String reason) async {
    if (_asking) return AuthResult.cancelled;
    _asking = true;
    try {
      return await _authenticate(reason);
    } finally {
      _asking = false;
      _leftAt = null;
    }
  }

  Future<AuthResult> unlock(String reason) async {
    final result = await ask(reason);
    if (result == AuthResult.ok) {
      locked = false;
      notifyListeners();
    }
    return result;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final enabled = _gate.settings.appLockEnabled;
    covered = enabled && state != AppLifecycleState.resumed;
    if (state == AppLifecycleState.hidden && !_asking) {
      _leftAt = DateTime.now();
    }
    if (state == AppLifecycleState.resumed && !_asking && _leftAt != null) {
      final away = DateTime.now().difference(_leftAt!);
      _leftAt = null;
      // A clock moved backwards counts as time passed.
      if (enabled &&
          (away.isNegative ||
              away.inSeconds >= _gate.settings.lockTimeoutSeconds)) {
        locked = true;
      }
    }
    notifyListeners();
  }

  /// Back must not move the hidden screens behind the lock.
  @override
  Future<bool> didPopRoute() async => locked;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Supplied at startup.
final lockProvider = Provider<LockController>(
  (_) => throw StateError('Ledger is not open'),
);
