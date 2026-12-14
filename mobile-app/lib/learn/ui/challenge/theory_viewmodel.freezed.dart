// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'theory_viewmodel.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TheoryState {

 List<QuestionItem> get questions; List<int?> get selected; int get current; TheoryStage get stage; List<bool> get results; List<int?> get graded; bool get passed;
/// Create a copy of TheoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TheoryStateCopyWith<TheoryState> get copyWith => _$TheoryStateCopyWithImpl<TheoryState>(this as TheoryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TheoryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TheoryState&&const DeepCollectionEquality().equals(other.questions, _this.questions)&&const DeepCollectionEquality().equals(other.selected, _this.selected)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&const DeepCollectionEquality().equals(other.results, _this.results)&&const DeepCollectionEquality().equals(other.graded, _this.graded)&&(identical(other.passed, _this.passed) || other.passed == _this.passed));
}


@override
int get hashCode {
  final _this = this as TheoryState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.questions),const DeepCollectionEquality().hash(_this.selected),_this.current,_this.stage,const DeepCollectionEquality().hash(_this.results),const DeepCollectionEquality().hash(_this.graded),_this.passed);
}

@override
String toString() {
  final _this = this as TheoryState;
  return 'TheoryState(questions: ${_this.questions}, selected: ${_this.selected}, current: ${_this.current}, stage: ${_this.stage}, results: ${_this.results}, graded: ${_this.graded}, passed: ${_this.passed})';
}


}

/// @nodoc
abstract mixin class $TheoryStateCopyWith<$Res>  {
  factory $TheoryStateCopyWith(TheoryState value, $Res Function(TheoryState) _then) = _$TheoryStateCopyWithImpl;
@useResult
$Res call({
 List<QuestionItem> questions, List<int?> selected, int current, TheoryStage stage, List<bool> results, List<int?> graded, bool passed
});




}
/// @nodoc
class _$TheoryStateCopyWithImpl<$Res>
    implements $TheoryStateCopyWith<$Res> {
  _$TheoryStateCopyWithImpl(this._self, this._then);

  final TheoryState _self;
  final $Res Function(TheoryState) _then;

/// Create a copy of TheoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? questions = null,Object? selected = null,Object? current = null,Object? stage = null,Object? results = null,Object? graded = null,Object? passed = null,}) {
  return _then(TheoryState(
questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as List<QuestionItem>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as List<int?>,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as TheoryStage,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<bool>,graded: null == graded ? _self.graded : graded // ignore: cast_nullable_to_non_nullable
as List<int?>,passed: null == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TheoryState].
extension TheoryStatePatterns on TheoryState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TheoryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TheoryState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TheoryState value)  $default,){
final _that = this;
switch (_that) {
case _TheoryState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TheoryState value)?  $default,){
final _that = this;
switch (_that) {
case _TheoryState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<QuestionItem> questions,  List<int?> selected,  int current,  TheoryStage stage,  List<bool> results,  List<int?> graded,  bool passed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TheoryState() when $default != null:
return $default(_that.questions,_that.selected,_that.current,_that.stage,_that.results,_that.graded,_that.passed);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<QuestionItem> questions,  List<int?> selected,  int current,  TheoryStage stage,  List<bool> results,  List<int?> graded,  bool passed)  $default,) {final _that = this;
switch (_that) {
case _TheoryState():
return $default(_that.questions,_that.selected,_that.current,_that.stage,_that.results,_that.graded,_that.passed);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<QuestionItem> questions,  List<int?> selected,  int current,  TheoryStage stage,  List<bool> results,  List<int?> graded,  bool passed)?  $default,) {final _that = this;
switch (_that) {
case _TheoryState() when $default != null:
return $default(_that.questions,_that.selected,_that.current,_that.stage,_that.results,_that.graded,_that.passed);case _:
  return null;

}
}

}

/// @nodoc


class _TheoryState extends TheoryState {
  const _TheoryState({required  List<QuestionItem> questions, required  List<int?> selected, this.current = 0, this.stage = TheoryStage.answering,  List<bool> results = const [],  List<int?> graded = const [], this.passed = false}): _questions = questions,_selected = selected,_results = results,_graded = graded,super._();
  

 final  List<QuestionItem> _questions;
@override List<QuestionItem> get questions {
  if (_questions is EqualUnmodifiableListView) return _questions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questions);
}

 final  List<int?> _selected;
@override List<int?> get selected {
  if (_selected is EqualUnmodifiableListView) return _selected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_selected);
}

@override@JsonKey() final  int current;
@override@JsonKey() final  TheoryStage stage;
 final  List<bool> _results;
@override@JsonKey() List<bool> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

 final  List<int?> _graded;
@override@JsonKey() List<int?> get graded {
  if (_graded is EqualUnmodifiableListView) return _graded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_graded);
}

@override@JsonKey() final  bool passed;

/// Create a copy of TheoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TheoryStateCopyWith<_TheoryState> get copyWith => __$TheoryStateCopyWithImpl<_TheoryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TheoryState&&const DeepCollectionEquality().equals(other.questions, _questions)&&const DeepCollectionEquality().equals(other.selected, _selected)&&(identical(other.current, current) || other.current == current)&&(identical(other.stage, stage) || other.stage == stage)&&const DeepCollectionEquality().equals(other.results, _results)&&const DeepCollectionEquality().equals(other.graded, _graded)&&(identical(other.passed, passed) || other.passed == passed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_questions),const DeepCollectionEquality().hash(_selected),current,stage,const DeepCollectionEquality().hash(_results),const DeepCollectionEquality().hash(_graded),passed);
}

@override
String toString() {
    return 'TheoryState(questions: $questions, selected: $selected, current: $current, stage: $stage, results: $results, graded: $graded, passed: $passed)';
}


}

/// @nodoc
abstract mixin class _$TheoryStateCopyWith<$Res> implements $TheoryStateCopyWith<$Res> {
  factory _$TheoryStateCopyWith(_TheoryState value, $Res Function(_TheoryState) _then) = __$TheoryStateCopyWithImpl;
@override @useResult
$Res call({
 List<QuestionItem> questions, List<int?> selected, int current, TheoryStage stage, List<bool> results, List<int?> graded, bool passed
});




}
/// @nodoc
class __$TheoryStateCopyWithImpl<$Res>
    implements _$TheoryStateCopyWith<$Res> {
  __$TheoryStateCopyWithImpl(this._self, this._then);

  final _TheoryState _self;
  final $Res Function(_TheoryState) _then;

/// Create a copy of TheoryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? questions = null,Object? selected = null,Object? current = null,Object? stage = null,Object? results = null,Object? graded = null,Object? passed = null,}) {
  return _then(_TheoryState(
questions: null == questions ? _self._questions : questions // ignore: cast_nullable_to_non_nullable
as List<QuestionItem>,selected: null == selected ? _self._selected : selected // ignore: cast_nullable_to_non_nullable
as List<int?>,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as TheoryStage,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<bool>,graded: null == graded ? _self._graded : graded // ignore: cast_nullable_to_non_nullable
as List<int?>,passed: null == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
