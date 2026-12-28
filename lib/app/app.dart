import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/database/app_database.dart';
import '../core/database/open_database.dart';
import '../core/database/tables.dart';
import '../core/widgets/common.dart';
import '../core/widgets/state_message.dart';
import '../features/lock/lock_controller.dart';
import '../features/lock/lock_screens.dart';
import '../features/quest/pip.dart';
import '../features/settings/settings_repository.dart';
import '../l10n/app_localizations.dart';
import 'gate.dart';
import 'providers.dart';
import 'router.dart';
import 'theme.dart';

/// Opens the ledger, then shows the app. A failure never deletes anything.
class PocketQuestApp extends StatefulWidget {
  const PocketQuestApp({
    super.key,
    required this.open,
    required this.erase,
    this.authenticate = authenticateWithDevice,
    this.initialLocation = '/home',
  });

  final Future<AppDatabase> Function() open;

  /// Deletes the ledger file and its key. Called only after the user confirms twice.
  final Future<void> Function() erase;
  final Authenticate authenticate;
  final String initialLocation;

  @override
  State<PocketQuestApp> createState() => _PocketQuestAppState();
}

class _PocketQuestAppState extends State<PocketQuestApp> {
  AppDatabase? _db;
  AppGate? _gate;
  LockController? _lock;
  GoRouter? _router;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final db = _db ??= await widget.open();
      final gate = await AppGate.load(SettingsRepository(db));
      if (!mounted) return gate.dispose();
      setState(() {
        _gate = gate;
        // Before the router, so it hears the Back button first.
        _lock = LockController(gate, widget.authenticate);
        _router = buildRouter(gate, initialLocation: widget.initialLocation);
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _erase() async {
    final router = _router, lock = _lock, gate = _gate, db = _db;
    setState(() {
      _router = null;
      _error = null;
    });
    await WidgetsBinding.instance.endOfFrame;
    router?.dispose();
    lock?.dispose();
    gate?.dispose();
    _lock = null;
    _gate = null;
    _db = null;
    try {
      await db?.close();
      await widget.erase();
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
      return;
    }
    await _start();
  }

  @override
  void dispose() {
    _router?.dispose();
    _lock?.dispose();
    _gate?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = _router;
    if (router == null) {
      return _material(
        home: Builder(
          builder: (context) {
            final t = AppLocalizations.of(context);
            if (_error == null) {
              return const Scaffold(
                body: Center(child: HoppingPip(pip: Pip(size: 96))),
              );
            }
            final keyLost = _error is DatabaseKeyMissing;
            return Scaffold(
              body: StateMessage(
                icon: Icons.lock_outline,
                title: t.ledgerLockedTitle,
                body: keyLost ? t.ledgerKeyMissing : t.ledgerOpenFailed,
                actionLabel: t.tryAgain,
                onAction: () {
                  setState(() => _error = null);
                  _start();
                },
              ),
              // Without its key a ledger can never open, so there must be a way forward.
              bottomNavigationBar: !keyLost
                  ? null
                  : SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(Space.lg),
                        child: TextButton(
                          onPressed: () async {
                            final yes = await confirm(
                              context,
                              title: t.deleteAllTitle,
                              body: t.startOverBody,
                              action: t.startOver,
                            );
                            if (yes) await _erase();
                          },
                          child: Text(t.startOver),
                        ),
                      ),
                    ),
            );
          },
        ),
      );
    }
    return ProviderScope(
      retry: (_, _) => null, // errors show a Try again button instead
      key: ObjectKey(_db),
      overrides: [
        databaseProvider.overrideWithValue(_db!),
        lockProvider.overrideWithValue(_lock!),
        eraseProvider.overrideWithValue(_erase),
      ],
      child: Consumer(
        builder: (context, ref, _) => _material(
          router: router,
          mode: switch (ref.watch(settingsProvider).value?.theme) {
            ThemeChoice.light => ThemeMode.light,
            ThemeChoice.dark => ThemeMode.dark,
            _ => ThemeMode.system,
          },
        ),
      ),
    );
  }

  /// Keeps the clock and gesture bar readable on screens without a top bar.
  static SystemUiOverlayStyle _systemBars(Brightness theme) {
    final icons = theme == Brightness.dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
    );
  }

  static final _light = buildTheme(Brightness.light);
  static final _dark = buildTheme(Brightness.dark);

  Widget _material({
    Widget? home,
    GoRouter? router,
    ThemeMode mode = ThemeMode.system,
  }) {
    String title(BuildContext context) => AppLocalizations.of(context).appTitle;
    const delegates = AppLocalizations.localizationsDelegates;
    const locales = AppLocalizations.supportedLocales;
    return router == null
        ? MaterialApp(
            onGenerateTitle: title,
            localizationsDelegates: delegates,
            supportedLocales: locales,
            theme: _light,
            darkTheme: _dark,
            home: home,
          )
        : MaterialApp.router(
            onGenerateTitle: title,
            localizationsDelegates: delegates,
            supportedLocales: locales,
            theme: _light,
            darkTheme: _dark,
            themeMode: mode,
            routerConfig: router,
            builder: (context, child) => AnnotatedRegion(
              value: _systemBars(Theme.of(context).brightness),
              child: LockGate(child: child!),
            ),
          );
  }
}
