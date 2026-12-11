import 'dart:async';

import 'package:freecodecamp/services/analytics_service.dart';
import 'package:freecodecamp/services/app_preferences_service.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/settings/services/app_info_service.dart';
import 'package:freecodecamp/settings/services/learning_reminder_service.dart';
import 'package:freecodecamp/utils/riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_viewmodel.freezed.dart';
part 'settings_viewmodel.g.dart';

@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(false) bool busy,
    bool? pendingReminder,
  }) = _SettingsState;
}

const _saveFailed = 'Could not save this change. Please try again.';

@riverpod
class SettingsNotifier extends _$SettingsNotifier {
  @override
  SettingsState build() => const SettingsState();

  Future<String?> signOut() {
    return _runBusy(
      () => ref.read(authProvider.notifier).signOut(),
      failure: _saveFailed,
    );
  }

  // Only pendingReminder changes, so the rest of the screen stays untouched.
  Future<String?> setDailyReminder(bool enabled) async {
    if (state.busy || state.pendingReminder != null) return null;
    state = state.copyWith(pendingReminder: enabled);
    final analytics = ref.read(analyticsProvider);
    try {
      await ref.read(appPreferencesProvider.notifier).setDailyReminder(enabled);
      unawaited(analytics.learningReminderSet(enabled: enabled));
      return null;
    } on ReminderPermissionDenied {
      return 'Allow notifications in your device settings to enable reminders.';
    } catch (_) {
      return _saveFailed;
    } finally {
      if (ref.mounted) state = state.copyWith(pendingReminder: null);
    }
  }

  Future<String?> _runBusy(
    Future<void> Function() action, {
    required String failure,
  }) async {
    if (state.busy) return null;
    state = state.copyWith(busy: true);
    try {
      await action();
      return null;
    } catch (_) {
      return failure;
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }
}

@Riverpod(retry: noRetry)
Future<PackageInfo> appVersion(Ref ref) {
  return ref.watch(settingsAppInfoServiceProvider).getAppInfo();
}
