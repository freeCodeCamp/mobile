// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camp_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(campCompleted)
final campCompletedProvider = CampCompletedProvider._();

final class CampCompletedProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  CampCompletedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campCompletedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campCompletedHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return campCompleted(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$campCompletedHash() => r'c93b465eb68d5dfb5828c7949ad8c31728fc4c48';

@ProviderFor(campBlocks)
final campBlocksProvider = CampBlocksProvider._();

final class CampBlocksProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  CampBlocksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campBlocksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campBlocksHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return campBlocks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$campBlocksHash() => r'64025f9065081c9a7f55765c8e3d63eccd4ba593';

@ProviderFor(campBlockProgress)
final campBlockProgressProvider = CampBlockProgressProvider._();

final class CampBlockProgressProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  CampBlockProgressProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campBlockProgressProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campBlockProgressHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return campBlockProgress(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$campBlockProgressHash() => r'3e35c44b270f2cd0e3897187f58efd7ac5be8332';

@ProviderFor(campShowDonate)
final campShowDonateProvider = CampShowDonateProvider._();

final class CampShowDonateProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  CampShowDonateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campShowDonateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campShowDonateHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return campShowDonate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$campShowDonateHash() => r'39afbccca96c72e7dd647afb890fd3a0ee173a78';

@ProviderFor(campWorld)
final campWorldProvider = CampWorldProvider._();

final class CampWorldProvider
    extends
        $FunctionalProvider<
          AsyncValue<CampWorld>,
          CampWorld,
          FutureOr<CampWorld>
        >
    with $FutureModifier<CampWorld>, $FutureProvider<CampWorld> {
  CampWorldProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'campWorldProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campWorldHash();

  @$internal
  @override
  $FutureProviderElement<CampWorld> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<CampWorld> create(Ref ref) {
    return campWorld(ref);
  }
}

String _$campWorldHash() => r'412195b62bca78fb3597236d4d263481afeab52e';

@ProviderFor(campScene)
final campSceneProvider = CampSceneProvider._();

final class CampSceneProvider
    extends
        $FunctionalProvider<
          AsyncValue<CampScene>,
          CampScene,
          FutureOr<CampScene>
        >
    with $FutureModifier<CampScene>, $FutureProvider<CampScene> {
  CampSceneProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'campSceneProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campSceneHash();

  @$internal
  @override
  $FutureProviderElement<CampScene> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<CampScene> create(Ref ref) {
    return campScene(ref);
  }
}

String _$campSceneHash() => r'cc77bfc4da266f439fc3e2e2adf0e419d5adbd6d';
