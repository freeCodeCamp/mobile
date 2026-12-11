import 'package:freecodecamp/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences_repository.g.dart';

@Riverpod(keepAlive: true, retry: noRetry)
Future<SettingsPreferencesRepository> settingsPreferencesRepository(
  Ref ref,
) async {
  return SettingsPreferencesRepository(await SharedPreferences.getInstance());
}

class SettingsPreferencesRepository {
  SettingsPreferencesRepository(this._prefs);

  static const _reminderKey = 'daily_learning_reminder_enabled';

  final SharedPreferences _prefs;

  bool? readReminder() => _prefs.getBool(_reminderKey);

  Future<void> writeReminder(bool value) {
    return _write(() => _prefs.setBool(_reminderKey, value), 'the reminder');
  }

  Future<void> clear() {
    return _write(_prefs.clear, 'the preferences');
  }

  Future<void> _write(Future<bool> Function() write, String subject) async {
    try {
      if (!await write()) {
        throw StateError('Could not save $subject');
      }
    } catch (_) {
      // SharedPreferences updates its memory cache before the platform write.
      await _prefs.reload();
      rethrow;
    }
  }
}
