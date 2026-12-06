import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_client.dart';
import 'travel_repository.dart';

abstract interface class PreferencesStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class SecurePreferences implements PreferencesStore {
  final _storage = const FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

class AppState extends ChangeNotifier {
  AppState(this.repository, {PreferencesStore? preferences})
    : preferences = preferences ?? SecurePreferences() {
    repository.api.onUnauthenticated = () {
      user = null;
      notifyListeners();
      unawaited(repository.sessions.clearToken().catchError((_) {}));
    };
  }

  final TravelRepository repository;
  final PreferencesStore preferences;
  Json? user;
  bool starting = true;
  String? startError;
  String language = 'en';
  double textSize = 1;
  bool get malay => language == 'ms';
  String t(String en, String ms) => malay ? ms : en;

  Future<void> initialize() async {
    starting = true;
    startError = null;
    notifyListeners();
    try {
      language = await preferences.read('language') == 'ms' ? 'ms' : 'en';
      final storedSize =
          double.tryParse(await preferences.read('text_size') ?? '1') ?? 1;
      textSize = const [1.0, 1.25, 1.5, 2.0].contains(storedSize)
          ? storedSize
          : 1.0;
      user = await repository.restoreSession();
      if (user != null) {
        language = user!['preferred_language'] == 'ms' ? 'ms' : 'en';
      }
    } on ApiException catch (e) {
      if (e.status != 401) startError = e.message;
    } catch (_) {
      startError = t(
        'Unable to read your saved session. Please try again.',
        'Sesi tersimpan tidak dapat dibaca. Sila cuba lagi.',
      );
    }
    starting = false;
    notifyListeners();
  }

  void authenticated(Json value) {
    user = value;
    language = value['preferred_language'] == 'ms' ? 'ms' : 'en';
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    if (user != null) {
      user = await repository.updateProfile({'preferred_language': value});
    }
    await preferences.write('language', value);
    language = value;
    notifyListeners();
  }

  Future<void> setTextSize(double value) async {
    await preferences.write('text_size', value.toString());
    textSize = value;
    notifyListeners();
  }

  Future<void> updateProfile(Json values) async {
    user = await repository.updateProfile(values);
    notifyListeners();
  }

  Future<void> signOut() async {
    await repository.signOut();
    user = null;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  AppState get app => AppScope.of(this);
  String t(String en, String ms) => app.t(en, ms);
}
