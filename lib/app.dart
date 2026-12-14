import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/app_state.dart';
import 'l10n/translations.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/colors.dart';

/// The root widget: creates the app state and the router once and builds MaterialApp.
class KappApp extends StatefulWidget {
  const KappApp({super.key, this.state});

  /// Tests can pass their own state (for example already signed in).
  final AppState? state;

  @override
  State<KappApp> createState() => _KappAppState();
}

class _KappAppState extends State<KappApp> {
  late final AppState _state = widget.state ?? AppState();
  late final GoRouter _router = buildRouter(_state);

  @override
  void dispose() {
    _router.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider (package provider) makes the one AppState available to every
    // screen. Screens read it with context.watch<AppState>() (rebuilds on change) or
    // context.read<AppState>() (button handlers that only call a method).
    // `.value` is used because the state is created and disposed by this widget.
    return ChangeNotifierProvider<AppState>.value(
      value: _state,
      // ListenableBuilder rebuilds MaterialApp when the language or appearance changes.
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => MaterialApp.router(
          title: 'Käpp',
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          theme: buildKappTheme(KappColors.light, Brightness.light),
          darkTheme: buildKappTheme(KappColors.dark, Brightness.dark),
          themeMode: _state.themeMode,
          locale: _state.locale,
          supportedLocales: [for (final code in Translations.supportedLanguages) Locale(code)],
          localizationsDelegates: const [
            TranslationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // Phone languages other than Estonian, English or Russian get Estonian.
          localeResolutionCallback: (device, supported) =>
              supported.firstWhere((l) => l.languageCode == device?.languageCode, orElse: () => supported.first),
        ),
      ),
    );
  }
}
