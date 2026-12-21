// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'success_sound_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(successSoundService)
final successSoundServiceProvider = SuccessSoundServiceProvider._();

final class SuccessSoundServiceProvider
    extends
        $FunctionalProvider<
          SuccessSoundService,
          SuccessSoundService,
          SuccessSoundService
        >
    with $Provider<SuccessSoundService> {
  SuccessSoundServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'successSoundServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$successSoundServiceHash();

  @$internal
  @override
  $ProviderElement<SuccessSoundService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SuccessSoundService create(Ref ref) {
    return successSoundService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SuccessSoundService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SuccessSoundService>(value),
    );
  }
}

String _$successSoundServiceHash() =>
    r'7cef0cf6839e250186afb6465036f65de6da789a';
