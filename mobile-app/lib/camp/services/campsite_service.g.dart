// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campsite_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(campsiteService)
final campsiteServiceProvider = CampsiteServiceProvider._();

final class CampsiteServiceProvider
    extends
        $FunctionalProvider<CampsiteService, CampsiteService, CampsiteService>
    with $Provider<CampsiteService> {
  CampsiteServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campsiteServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campsiteServiceHash();

  @$internal
  @override
  $ProviderElement<CampsiteService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CampsiteService create(Ref ref) {
    return campsiteService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CampsiteService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CampsiteService>(value),
    );
  }
}

String _$campsiteServiceHash() => r'4c93825c4643148811a7082feedc8958f3344d5f';
