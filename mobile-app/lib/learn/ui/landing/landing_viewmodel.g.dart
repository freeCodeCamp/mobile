// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'landing_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(motivationalQuote)
final motivationalQuoteProvider = MotivationalQuoteProvider._();

final class MotivationalQuoteProvider
    extends
        $FunctionalProvider<
          AsyncValue<MotivationalQuote>,
          MotivationalQuote,
          FutureOr<MotivationalQuote>
        >
    with
        $FutureModifier<MotivationalQuote>,
        $FutureProvider<MotivationalQuote> {
  MotivationalQuoteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'motivationalQuoteProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$motivationalQuoteHash();

  @$internal
  @override
  $FutureProviderElement<MotivationalQuote> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MotivationalQuote> create(Ref ref) {
    return motivationalQuote(ref);
  }
}

String _$motivationalQuoteHash() => r'92f518bd2c1edf843c6598880e5bd945610a7c59';

@ProviderFor(coursePercentage)
final coursePercentageProvider = CoursePercentageFamily._();

final class CoursePercentageProvider
    extends $FunctionalProvider<AsyncValue<int?>, int?, FutureOr<int?>>
    with $FutureModifier<int?>, $FutureProvider<int?> {
  CoursePercentageProvider._({
    required CoursePercentageFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'coursePercentageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$coursePercentageHash();

  @override
  String toString() {
    return r'coursePercentageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int?> create(Ref ref) {
    final argument = this.argument as String;
    return coursePercentage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CoursePercentageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$coursePercentageHash() => r'1bbbf46c4ffdde838b3215e4cf0d394156f75316';

final class CoursePercentageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int?>, String> {
  CoursePercentageFamily._()
    : super(
        retry: noRetry,
        name: r'coursePercentageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CoursePercentageProvider call(String dashedName) =>
      CoursePercentageProvider._(argument: dashedName, from: this);

  @override
  String toString() => r'coursePercentageProvider';
}
