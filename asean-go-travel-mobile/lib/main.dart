import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/api_client.dart';
import 'core/app_state.dart';
import 'core/session_store.dart';
import 'core/travel_repository.dart';
import 'screens/auth.dart';
import 'screens/shell.dart';
import 'ui/design.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TravelApp());
}

class TravelApp extends StatefulWidget {
  const TravelApp({super.key, this.state});
  final AppState? state;
  @override
  State<TravelApp> createState() => _TravelAppState();
}

class _TravelAppState extends State<TravelApp> {
  late final state =
      widget.state ??
      AppState(TravelRepository(ApiClient(), SecureSessionStore()));
  final navigator = GlobalKey<NavigatorState>();
  bool wasSignedIn = false;
  @override
  void initState() {
    super.initState();
    state.addListener(sessionChanged);
    unawaited(state.initialize());
  }

  void sessionChanged() {
    if (wasSignedIn && state.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) navigator.currentState?.popUntil((route) => route.isFirst);
      });
    }
    wasSignedIn = state.user != null;
  }

  @override
  void dispose() {
    state.removeListener(sessionChanged);
    if (widget.state == null) {
      state.repository.api.close();
      state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: AnimatedBuilder(
      animation: state,
      builder: (context, _) => MaterialApp(
        title: 'ASEAN Go Travel',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigator,
        theme: travelTheme(),
        locale: state.language == 'en'
            ? const Locale('en', 'GB')
            : const Locale('ms'),
        supportedLocales: const [Locale('en', 'GB'), Locale('ms')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                media.textScaler.scale(1) * state.textSize,
              ),
            ),
            child: child!,
          );
        },
        home: state.starting
            ? const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Loading / Sedang dimuatkan',
                  ),
                ),
              )
            : state.startError != null
            ? Scaffold(
                body: PageBody(
                  children: [
                    Heading(
                      state.t('Let’s reconnect', 'Mari sambung semula'),
                      state.t(
                        'We could not open your saved session.',
                        'Sesi tersimpan anda tidak dapat dibuka.',
                      ),
                    ),
                    Notice(state.startError!, error: true),
                    ActionButton(
                      state.t('Try again', 'Cuba lagi'),
                      onPressed: state.initialize,
                      icon: Icons.refresh_rounded,
                    ),
                  ],
                ),
              )
            : state.user == null
            ? const AuthScreen()
            : const HomeShell(),
      ),
    ),
  );
}
