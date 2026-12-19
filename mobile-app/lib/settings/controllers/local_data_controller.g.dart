// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_data_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(downloadedStorageBytes)
final downloadedStorageBytesProvider = DownloadedStorageBytesProvider._();

final class DownloadedStorageBytesProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  DownloadedStorageBytesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadedStorageBytesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadedStorageBytesHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return downloadedStorageBytes(ref);
  }
}

String _$downloadedStorageBytesHash() =>
    r'8fb91c85b12ac920fbdb8ef098718671c658142e';

@ProviderFor(SettingsLocalDataResetNotifier)
final settingsLocalDataResetProvider =
    SettingsLocalDataResetNotifierProvider._();

final class SettingsLocalDataResetNotifierProvider
    extends $NotifierProvider<SettingsLocalDataResetNotifier, void> {
  SettingsLocalDataResetNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsLocalDataResetProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsLocalDataResetNotifierHash();

  @$internal
  @override
  SettingsLocalDataResetNotifier create() => SettingsLocalDataResetNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$settingsLocalDataResetNotifierHash() =>
    r'89fa6bf2d573574a77e73baacd52cbb93ba46cdd';

abstract class _$SettingsLocalDataResetNotifier extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
