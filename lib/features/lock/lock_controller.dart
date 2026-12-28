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
  LockController(this._gate, this._authenticate, {this.now = DateTime.now})
    : locked = _gate.settings.appLockEnabled {
    WidgetsBinding.instance.addObserver(this);
  }

  final AppGate _gate;
  final Authenticate _authenticate;
  final DateTime Function() now;

  bool locked;

  /// Hides records from the recent apps screen while the app is not in front.
  bool covered = false;
  bool _asking = false;
  DateTime? _leftAt;
  AppLifecycleState _state = AppLifecycleState.resumed;

  /// Every system prompt goes through here, because the prompt itself backgrounds the app.
  Future<AuthResult> ask(String reason) async {
    if (_asking) return AuthResult.cancelled;
    _asking = true;
    try {
      final result = await _authenticate(reason);
      if (result == AuthResult.ok) _leftAt = null;
      return result;
    } finally {
      _asking = false;
      _lockIfAwayTooLong();
      notifyListeners();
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
    // shortcut: Android reports leaving about a second late, so a quicker return stays
    // unlocked. Using `inactive` would also lock for the notification shade.
    // Android also reports hidden on the way back, straight after paused.
    if (state == AppLifecycleState.hidden &&
        _state != AppLifecycleState.paused) {
      _leftAt ??= now();
    }
    _state = state;
    _lockIfAwayTooLong();
    notifyListeners();
  }

  void _lockIfAwayTooLong() {
    final leftAt = _leftAt;
    if (_asking || leftAt == null || _state != AppLifecycleState.resumed) {
      return;
    }
    _leftAt = null;
    final away = now().difference(leftAt);
    final settings = _gate.settings;
    // A clock moved backwards counts as time passed.
    if (settings.appLockEnabled &&
        (away.isNegative || away.inSeconds >= settings.lockTimeoutSeconds)) {
      locked = true;
    }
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
