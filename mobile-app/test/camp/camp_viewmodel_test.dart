import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/auth/models/user_model.dart';
import 'package:freecodecamp/camp/ui/camp/camp_viewmodel.dart';
import 'package:freecodecamp/services/auth_service.dart';

class _MemoryAuth extends AuthNotifier {
  _MemoryAuth(this._user);
  final FccUserModel? _user;

  @override
  Future<FccUserModel?> build() async => _user;

  @override
  Future<void> refresh() async {}
}

FccUserModel _user({required bool donating}) => FccUserModel(
  id: 'camp-user',
  email: 'camp@example.invalid',
  username: 'camp-learner',
  name: 'Camp Learner',
  joinDate: DateTime(2024),
  isDonating: donating,
);

void main() {
  Future<bool> showDonate(FccUserModel? user) async {
    final container = ProviderContainer(
      overrides: [authProvider.overrideWith(() => _MemoryAuth(user))],
    );
    addTearDown(container.dispose);
    container.listen(campShowDonateProvider, (_, _) {});
    await container.read(authProvider.future);
    return container.read(campShowDonateProvider);
  }

  test('donors are not asked to donate', () async {
    expect(await showDonate(_user(donating: true)), isFalse);
  });

  test('everyone else sees the donate card', () async {
    expect(await showDonate(_user(donating: false)), isTrue);
    expect(await showDonate(null), isTrue);
  });
}
