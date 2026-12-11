// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_and_account_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DataAndAccountNotifier)
final dataAndAccountProvider = DataAndAccountNotifierProvider._();

final class DataAndAccountNotifierProvider
    extends $NotifierProvider<DataAndAccountNotifier, bool> {
  DataAndAccountNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataAndAccountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataAndAccountNotifierHash();

  @$internal
  @override
  DataAndAccountNotifier create() => DataAndAccountNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$dataAndAccountNotifierHash() =>
    r'07191ea230d95806b2c6524bd23ed69089554331';

abstract class _$DataAndAccountNotifier extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
