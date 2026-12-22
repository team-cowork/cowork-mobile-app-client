// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pull_request_board_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PullRequestBoardResponse {

 List<PullRequestSummaryResponse> get draft; List<PullRequestSummaryResponse> get inReview;
/// Create a copy of PullRequestBoardResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PullRequestBoardResponseCopyWith<PullRequestBoardResponse> get copyWith => _$PullRequestBoardResponseCopyWithImpl<PullRequestBoardResponse>(this as PullRequestBoardResponse, _$identity);

  /// Serializes this PullRequestBoardResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PullRequestBoardResponse&&const DeepCollectionEquality().equals(other.draft, draft)&&const DeepCollectionEquality().equals(other.inReview, inReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(draft),const DeepCollectionEquality().hash(inReview));

@override
String toString() {
  return 'PullRequestBoardResponse(draft: $draft, inReview: $inReview)';
}


}

/// @nodoc
abstract mixin class $PullRequestBoardResponseCopyWith<$Res>  {
  factory $PullRequestBoardResponseCopyWith(PullRequestBoardResponse value, $Res Function(PullRequestBoardResponse) _then) = _$PullRequestBoardResponseCopyWithImpl;
@useResult
$Res call({
 List<PullRequestSummaryResponse> draft, List<PullRequestSummaryResponse> inReview
});




}
/// @nodoc
class _$PullRequestBoardResponseCopyWithImpl<$Res>
    implements $PullRequestBoardResponseCopyWith<$Res> {
  _$PullRequestBoardResponseCopyWithImpl(this._self, this._then);

  final PullRequestBoardResponse _self;
  final $Res Function(PullRequestBoardResponse) _then;

/// Create a copy of PullRequestBoardResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? draft = null,Object? inReview = null,}) {
  return _then(_self.copyWith(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as List<PullRequestSummaryResponse>,inReview: null == inReview ? _self.inReview : inReview // ignore: cast_nullable_to_non_nullable
as List<PullRequestSummaryResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [PullRequestBoardResponse].
extension PullRequestBoardResponsePatterns on PullRequestBoardResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PullRequestBoardResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PullRequestBoardResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PullRequestBoardResponse value)  $default,){
final _that = this;
switch (_that) {
case _PullRequestBoardResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PullRequestBoardResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PullRequestBoardResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PullRequestSummaryResponse> draft,  List<PullRequestSummaryResponse> inReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PullRequestBoardResponse() when $default != null:
return $default(_that.draft,_that.inReview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PullRequestSummaryResponse> draft,  List<PullRequestSummaryResponse> inReview)  $default,) {final _that = this;
switch (_that) {
case _PullRequestBoardResponse():
return $default(_that.draft,_that.inReview);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PullRequestSummaryResponse> draft,  List<PullRequestSummaryResponse> inReview)?  $default,) {final _that = this;
switch (_that) {
case _PullRequestBoardResponse() when $default != null:
return $default(_that.draft,_that.inReview);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PullRequestBoardResponse implements PullRequestBoardResponse {
  const _PullRequestBoardResponse({final  List<PullRequestSummaryResponse> draft = const [], final  List<PullRequestSummaryResponse> inReview = const []}): _draft = draft,_inReview = inReview;
  factory _PullRequestBoardResponse.fromJson(Map<String, dynamic> json) => _$PullRequestBoardResponseFromJson(json);

 final  List<PullRequestSummaryResponse> _draft;
@override@JsonKey() List<PullRequestSummaryResponse> get draft {
  if (_draft is EqualUnmodifiableListView) return _draft;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_draft);
}

 final  List<PullRequestSummaryResponse> _inReview;
@override@JsonKey() List<PullRequestSummaryResponse> get inReview {
  if (_inReview is EqualUnmodifiableListView) return _inReview;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_inReview);
}


/// Create a copy of PullRequestBoardResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PullRequestBoardResponseCopyWith<_PullRequestBoardResponse> get copyWith => __$PullRequestBoardResponseCopyWithImpl<_PullRequestBoardResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PullRequestBoardResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PullRequestBoardResponse&&const DeepCollectionEquality().equals(other._draft, _draft)&&const DeepCollectionEquality().equals(other._inReview, _inReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_draft),const DeepCollectionEquality().hash(_inReview));

@override
String toString() {
  return 'PullRequestBoardResponse(draft: $draft, inReview: $inReview)';
}


}

/// @nodoc
abstract mixin class _$PullRequestBoardResponseCopyWith<$Res> implements $PullRequestBoardResponseCopyWith<$Res> {
  factory _$PullRequestBoardResponseCopyWith(_PullRequestBoardResponse value, $Res Function(_PullRequestBoardResponse) _then) = __$PullRequestBoardResponseCopyWithImpl;
@override @useResult
$Res call({
 List<PullRequestSummaryResponse> draft, List<PullRequestSummaryResponse> inReview
});




}
/// @nodoc
class __$PullRequestBoardResponseCopyWithImpl<$Res>
    implements _$PullRequestBoardResponseCopyWith<$Res> {
  __$PullRequestBoardResponseCopyWithImpl(this._self, this._then);

  final _PullRequestBoardResponse _self;
  final $Res Function(_PullRequestBoardResponse) _then;

/// Create a copy of PullRequestBoardResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? inReview = null,}) {
  return _then(_PullRequestBoardResponse(
draft: null == draft ? _self._draft : draft // ignore: cast_nullable_to_non_nullable
as List<PullRequestSummaryResponse>,inReview: null == inReview ? _self._inReview : inReview // ignore: cast_nullable_to_non_nullable
as List<PullRequestSummaryResponse>,
  ));
}


}

// dart format on
