// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campsite_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(campsiteRepository)
final campsiteRepositoryProvider = CampsiteRepositoryProvider._();

final class CampsiteRepositoryProvider
    extends
        $FunctionalProvider<
          CampsiteRepository,
          CampsiteRepository,
          CampsiteRepository
        >
    with $Provider<CampsiteRepository> {
  CampsiteRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campsiteRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campsiteRepositoryHash();

  @$internal
  @override
  $ProviderElement<CampsiteRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CampsiteRepository create(Ref ref) {
    return campsiteRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CampsiteRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CampsiteRepository>(value),
    );
  }
}

String _$campsiteRepositoryHash() =>
    r'bfb19d22a13bcc79db1f155274e85e68d67644d1';
