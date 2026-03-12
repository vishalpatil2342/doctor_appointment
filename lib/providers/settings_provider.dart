import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. A provider to hold the SharedPreferences instance (initialized in main.dart)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

// 2. StateNotifier to manage the settings and persist them instantly
class SettingsNotifier extends StateNotifier<Map<String, bool>> {
  final SharedPreferences prefs;

  SettingsNotifier(this.prefs) : super({
    'notifications': prefs.getBool('notifications') ?? true,
    'darkMode': prefs.getBool('darkMode') ?? false,
  });

  void toggleNotifications(bool value) async {
    await prefs.setBool('notifications', value);
    state = {...state, 'notifications': value};
  }

  void toggleDarkMode(bool value) async {
    await prefs.setBool('darkMode', value);
    state = {...state, 'darkMode': value};
  }
}

// 3. The provider your UI will actually listen to
final settingsProvider = StateNotifierProvider<SettingsNotifier, Map<String, bool>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});