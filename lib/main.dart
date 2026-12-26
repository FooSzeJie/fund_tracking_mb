import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'core/storage/auth_session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sessionStorage = SecureAuthSessionStorage();
  final (storedSession, storedPrefs) = await (
    sessionStorage.loadSession(),
    sessionStorage.loadPreferences(),
  ).wait;

  runApp(
    ProviderScope(
      overrides: [
        authSessionStorageProvider.overrideWithValue(sessionStorage),
        appBootstrapDataProvider.overrideWithValue(
          AppBootstrapData(
            session: storedSession,
            preferences: storedPrefs,
          ),
        ),
      ],
      child: const PersonalFinanceApp(),
    ),
  );
}
