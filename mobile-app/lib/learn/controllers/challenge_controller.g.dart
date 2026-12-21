// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(challengeContent)
final challengeContentProvider = ChallengeContentFamily._();

final class ChallengeContentProvider
    extends
        $FunctionalProvider<
          AsyncValue<Challenge>,
          Challenge,
          FutureOr<Challenge>
        >
    with $FutureModifier<Challenge>, $FutureProvider<Challenge> {
  ChallengeContentProvider._({
    required ChallengeContentFamily super.from,
    required (String, String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'challengeContentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$challengeContentHash();

  @override
  String toString() {
    return r'challengeContentProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Challenge> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Challenge> create(Ref ref) {
    final argument = this.argument as (String, String, String);
    return challengeContent(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is ChallengeContentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$challengeContentHash() => r'c91b1c8d6424253a4be869b1e86d25656aabced3';

final class ChallengeContentFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Challenge>,
          (String, String, String)
        > {
  ChallengeContentFamily._()
    : super(
        retry: noRetry,
        name: r'challengeContentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChallengeContentProvider call(
    String superBlock,
    String block,
    String challengeId,
  ) => ChallengeContentProvider._(
    argument: (superBlock, block, challengeId),
    from: this,
  );

  @override
  String toString() => r'challengeContentProvider';
}

@ProviderFor(nextChallengePrefetch)
final nextChallengePrefetchProvider = NextChallengePrefetchFamily._();

final class NextChallengePrefetchProvider
    extends
        $FunctionalProvider<
          AsyncValue<Challenge?>,
          Challenge?,
          FutureOr<Challenge?>
        >
    with $FutureModifier<Challenge?>, $FutureProvider<Challenge?> {
  NextChallengePrefetchProvider._({
    required NextChallengePrefetchFamily super.from,
    required (Challenge, Block) super.argument,
  }) : super(
         retry: noRetry,
         name: r'nextChallengePrefetchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$nextChallengePrefetchHash();

  @override
  String toString() {
    return r'nextChallengePrefetchProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Challenge?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Challenge?> create(Ref ref) {
    final argument = this.argument as (Challenge, Block);
    return nextChallengePrefetch(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is NextChallengePrefetchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$nextChallengePrefetchHash() =>
    r'20c83c23bd2e029a1b5a0dece481bdc6a62bd393';

final class NextChallengePrefetchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Challenge?>, (Challenge, Block)> {
  NextChallengePrefetchFamily._()
    : super(
        retry: noRetry,
        name: r'nextChallengePrefetchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NextChallengePrefetchProvider call(Challenge current, Block block) =>
      NextChallengePrefetchProvider._(argument: (current, block), from: this);

  @override
  String toString() => r'nextChallengePrefetchProvider';
}
