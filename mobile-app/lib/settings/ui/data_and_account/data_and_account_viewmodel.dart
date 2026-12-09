import 'package:freecodecamp/settings/controllers/local_data_controller.dart';
import 'package:freecodecamp/settings/services/reset_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_and_account_viewmodel.g.dart';

// True while app data is being reset.
@riverpod
class DataAndAccountNotifier extends _$DataAndAccountNotifier {
  @override
  bool build() => false;

  Future<String?> resetLocalData() async {
    if (state) return null;
    state = true;
    try {
      await ref.read(settingsLocalDataResetProvider.notifier).reset();
      return 'Local app data cleared. Your online progress is safe.';
    } on DownloadsInProgress {
      return 'Finish or cancel your episode downloads before resetting.';
    } catch (_) {
      return 'Some local data could not be cleared. Please try again.';
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
