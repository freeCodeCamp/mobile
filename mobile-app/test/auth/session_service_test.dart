import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/auth/repositories/session_repository.dart';
import 'package:freecodecamp/auth/services/session_service.dart';

const _unverifiedMessage =
    'Please verify your email with your sign-in provider, or sign in with an email link.';

class _FakeRepository extends Fake implements AuthSessionRepository {
  _FakeRepository(this._loginError);

  final DioException _loginError;
  var tokensCleared = false;

  @override
  Future<String> webAuthLogin(String connection) async => 'access-token';

  @override
  Future<Response<void>> mobileLogin(String accessToken) async =>
      throw _loginError;

  @override
  Future<void> clearTokens() async => tokensCleared = true;
}

DioException _loginFailure(int statusCode, Object? body) {
  final request = RequestOptions(path: '/mobile-login');
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response(
      requestOptions: request,
      statusCode: statusCode,
      data: body,
    ),
  );
}

void main() {
  group('login rejected by mobile-login', () {
    test('401 with a message throws LoginRejectedException', () async {
      final repo = _FakeRepository(
        _loginFailure(401, {'type': 'danger', 'message': _unverifiedMessage}),
      );

      await expectLater(
        AuthSessionService(repo).loginWithProvider('google-oauth2'),
        throwsA(
          isA<LoginRejectedException>().having(
            (e) => e.message,
            'message',
            _unverifiedMessage,
          ),
        ),
      );
      expect(repo.tokensCleared, isTrue);
    });

    test('401 without a message rethrows the Dio error', () async {
      final repo = _FakeRepository(_loginFailure(401, null));

      await expectLater(
        AuthSessionService(repo).loginWithProvider('google-oauth2'),
        throwsA(isA<DioException>()),
      );
      expect(repo.tokensCleared, isTrue);
    });

    test('a non-401 error with a message rethrows the Dio error', () async {
      final repo = _FakeRepository(
        _loginFailure(500, {'message': 'Server error'}),
      );

      await expectLater(
        AuthSessionService(repo).loginWithProvider('google-oauth2'),
        throwsA(isA<DioException>()),
      );
    });
  });
}
