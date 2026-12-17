import 'dart:async';

import 'package:freecodecamp/auth/models/user_model.dart';
import 'package:freecodecamp/auth/repositories/session_repository.dart';
import 'package:freecodecamp/auth/services/profile_service.dart';
import 'package:freecodecamp/auth/services/session_service.dart';
import 'package:freecodecamp/services/analytics_service.dart';
import 'package:freecodecamp/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_service.g.dart';

extension AuthStatus on AsyncValue<FccUserModel?> {
  bool get isLoggedIn => value != null;
}

// NOTE: The signed-in user, or null when signed out. The only place auth state changes.
@Riverpod(keepAlive: true, retry: noRetry)
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<FccUserModel?> build() {
    final session = ref.watch(authSessionServiceProvider);

    // NOTE: Any authenticated call rejected with a 401 signs the user out everywhere.
    final sub = session.sessionExpired.listen((_) {
      state = const AsyncData(null);
    });
    ref.onDispose(sub.cancel);

    return session.restoreSession();
  }

  AuthSessionService get _session => ref.read(authSessionServiceProvider);

  // NOTE: Read before the await, because ref can't be used once the provider is disposed.
  AnalyticsService get _analytics => ref.read(analyticsProvider);

  Future<void> loginWithProvider(String connection) async {
    final analytics = _analytics;
    final user = await _session.loginWithProvider(connection);
    if (ref.mounted) state = AsyncData(user);
    unawaited(analytics.login(LoginMethod.fromConnection(connection)));
  }

  Future<void> loginWithEmailOtp(String email, String otp) async {
    final analytics = _analytics;
    final user = await _session.loginWithEmailOtp(email, otp);
    if (ref.mounted) state = AsyncData(user);
    unawaited(analytics.login(LoginMethod.email));
  }

  Future<void> refresh() async {
    if (state.hasError) {
      ref.invalidateSelf();
      return;
    }
    final previous = state.value;
    final userId = previous?.id;
    if (userId == null) return;

    final user = await _session.restoreSession();
    if (ref.mounted &&
        identical(state.value, previous) &&
        state.value?.id == userId &&
        (user == null || user.id == userId)) {
      state = AsyncData(user);
    }
  }

  Future<void> signOut() async {
    final analytics = _analytics;
    await _session.logout();
    if (ref.mounted) state = const AsyncData(null);
    unawaited(analytics.logout());
  }

  Future<ProfileSaveResult> saveProfile({
    required FccUserModel original,
    required FccUserModel draft,
  }) async {
    final result = await ref
        .read(profileServiceProvider)
        .save(
          original: original,
          draft: draft,
          isCurrentUser: () => ref.mounted && state.value?.id == original.id,
        );
    final user = result.user;
    if (ref.mounted &&
        user != null &&
        user.id == original.id &&
        state.value?.id == original.id) {
      state = AsyncData(user);
    }
    return result;
  }

  Future<void> deleteAccount() async {
    final user = state.value;
    if (user == null) throw SessionExpiredException();

    final analytics = _analytics;
    await _session.deleteAccount(user.id);
    if (ref.mounted) state = const AsyncData(null);
    unawaited(analytics.accountDeleted());
  }
}
