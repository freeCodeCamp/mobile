// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theory_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TheoryNotifier)
final theoryProvider = TheoryNotifierFamily._();

final class TheoryNotifierProvider
    extends $NotifierProvider<TheoryNotifier, TheoryState> {
  TheoryNotifierProvider._({
    required TheoryNotifierFamily super.from,
    required Challenge super.argument,
  }) : super(
         retry: null,
         name: r'theoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$theoryNotifierHash();

  @override
  String toString() {
    return r'theoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TheoryNotifier create() => TheoryNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TheoryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TheoryState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TheoryNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$theoryNotifierHash() => r'03784bd92597ce58dda99784343032a06f326211';

final class TheoryNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          TheoryNotifier,
          TheoryState,
          TheoryState,
          TheoryState,
          Challenge
        > {
  TheoryNotifierFamily._()
    : super(
        retry: null,
        name: r'theoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TheoryNotifierProvider call(Challenge challenge) =>
      TheoryNotifierProvider._(argument: challenge, from: this);

  @override
  String toString() => r'theoryProvider';
}

abstract class _$TheoryNotifier extends $Notifier<TheoryState> {
  late final _$args = ref.$arg as Challenge;
  Challenge get challenge => _$args;

  TheoryState build(Challenge challenge);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TheoryState, TheoryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TheoryState, TheoryState>,
              TheoryState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
