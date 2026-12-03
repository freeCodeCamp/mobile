// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camp_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$campBlocksHash() => r'047e88c648cbfa35b105f41f1d9fc1234eb047de';
