import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/database/app_database.dart';
import '../core/database/open_database.dart';
import '../core/database/tables.dart';
import '../core/widgets/state_message.dart';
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
    this.initialLocation = '/home',
  });

  final Future<AppDatabase> Function() open;
  final String initialLocation;

  @override
  State<PocketQuestApp> createState() => _PocketQuestAppState();
}

class _PocketQuestAppState extends State<PocketQuestApp> {
  AppDatabase? _db;
  AppGate? _gate;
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
        _router = buildRouter(gate, initialLocation: widget.initialLocation);
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _router?.dispose();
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
            return Scaffold(
              body: _error == null
                  ? null
                  : StateMessage(
                      icon: Icons.lock_outline,
                      title: t.ledgerLockedTitle,
                      body: _error is DatabaseKeyMissing
                          ? t.ledgerKeyMissing
                          : t.ledgerOpenFailed,
                      actionLabel: t.tryAgain,
                      onAction: () {
                        setState(() => _error = null);
                        _start();
                      },
                    ),
            );
          },
        ),
      );
    }
    return ProviderScope(
      retry: (_, _) => null, // errors show a Try again button instead
      overrides: [databaseProvider.overrideWithValue(_db!)],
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
          );
  }
}
