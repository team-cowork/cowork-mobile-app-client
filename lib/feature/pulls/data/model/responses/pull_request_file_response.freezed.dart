// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pull_request_file_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PullRequestFileResponse {

 String get filename;/// GitHub 변경 상태. `added`, `removed`, `modified`, `renamed` 등.
 String get status; int get additions; int get deletions;/// 바이너리이거나 너무 크면 GitHub 이 주지 않아 null 이다.
 String? get patch;
/// Create a copy of PullRequestFileResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PullRequestFileResponseCopyWith<PullRequestFileResponse> get copyWith => _$PullRequestFileResponseCopyWithImpl<PullRequestFileResponse>(this as PullRequestFileResponse, _$identity);

  /// Serializes this PullRequestFileResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PullRequestFileResponse&&(identical(other.filename, filename) || other.filename == filename)&&(identical(other.status, status) || other.status == status)&&(identical(other.additions, additions) || other.additions == additions)&&(identical(other.deletions, deletions) || other.deletions == deletions)&&(identical(other.patch, patch) || other.patch == patch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,filename,status,additions,deletions,patch);

@override
String toString() {
  return 'PullRequestFileResponse(filename: $filename, status: $status, additions: $additions, deletions: $deletions, patch: $patch)';
}


}

/// @nodoc
abstract mixin class $PullRequestFileResponseCopyWith<$Res>  {
  factory $PullRequestFileResponseCopyWith(PullRequestFileResponse value, $Res Function(PullRequestFileResponse) _then) = _$PullRequestFileResponseCopyWithImpl;
@useResult
$Res call({
 String filename, String status, int additions, int deletions, String? patch
});




}
/// @nodoc
class _$PullRequestFileResponseCopyWithImpl<$Res>
    implements $PullRequestFileResponseCopyWith<$Res> {
  _$PullRequestFileResponseCopyWithImpl(this._self, this._then);

  final PullRequestFileResponse _self;
  final $Res Function(PullRequestFileResponse) _then;

/// Create a copy of PullRequestFileResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filename = null,Object? status = null,Object? additions = null,Object? deletions = null,Object? patch = freezed,}) {
  return _then(_self.copyWith(
filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,additions: null == additions ? _self.additions : additions // ignore: cast_nullable_to_non_nullable
as int,deletions: null == deletions ? _self.deletions : deletions // ignore: cast_nullable_to_non_nullable
as int,patch: freezed == patch ? _self.patch : patch // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PullRequestFileResponse].
extension PullRequestFileResponsePatterns on PullRequestFileResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PullRequestFileResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PullRequestFileResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PullRequestFileResponse value)  $default,){
final _that = this;
switch (_that) {
case _PullRequestFileResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PullRequestFileResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PullRequestFileResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String filename,  String status,  int additions,  int deletions,  String? patch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PullRequestFileResponse() when $default != null:
return $default(_that.filename,_that.status,_that.additions,_that.deletions,_that.patch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String filename,  String status,  int additions,  int deletions,  String? patch)  $default,) {final _that = this;
switch (_that) {
case _PullRequestFileResponse():
return $default(_that.filename,_that.status,_that.additions,_that.deletions,_that.patch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String filename,  String status,  int additions,  int deletions,  String? patch)?  $default,) {final _that = this;
switch (_that) {
case _PullRequestFileResponse() when $default != null:
return $default(_that.filename,_that.status,_that.additions,_that.deletions,_that.patch);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PullRequestFileResponse implements PullRequestFileResponse {
  const _PullRequestFileResponse({required this.filename, this.status = 'modified', this.additions = 0, this.deletions = 0, this.patch});
  factory _PullRequestFileResponse.fromJson(Map<String, dynamic> json) => _$PullRequestFileResponseFromJson(json);

@override final  String filename;
/// GitHub 변경 상태. `added`, `removed`, `modified`, `renamed` 등.
@override@JsonKey() final  String status;
@override@JsonKey() final  int additions;
@override@JsonKey() final  int deletions;
/// 바이너리이거나 너무 크면 GitHub 이 주지 않아 null 이다.
@override final  String? patch;

/// Create a copy of PullRequestFileResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PullRequestFileResponseCopyWith<_PullRequestFileResponse> get copyWith => __$PullRequestFileResponseCopyWithImpl<_PullRequestFileResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PullRequestFileResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PullRequestFileResponse&&(identical(other.filename, filename) || other.filename == filename)&&(identical(other.status, status) || other.status == status)&&(identical(other.additions, additions) || other.additions == additions)&&(identical(other.deletions, deletions) || other.deletions == deletions)&&(identical(other.patch, patch) || other.patch == patch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,filename,status,additions,deletions,patch);

@override
String toString() {
  return 'PullRequestFileResponse(filename: $filename, status: $status, additions: $additions, deletions: $deletions, patch: $patch)';
}


}

/// @nodoc
abstract mixin class _$PullRequestFileResponseCopyWith<$Res> implements $PullRequestFileResponseCopyWith<$Res> {
  factory _$PullRequestFileResponseCopyWith(_PullRequestFileResponse value, $Res Function(_PullRequestFileResponse) _then) = __$PullRequestFileResponseCopyWithImpl;
@override @useResult
$Res call({
 String filename, String status, int additions, int deletions, String? patch
});




}
/// @nodoc
class __$PullRequestFileResponseCopyWithImpl<$Res>
    implements _$PullRequestFileResponseCopyWith<$Res> {
  __$PullRequestFileResponseCopyWithImpl(this._self, this._then);

  final _PullRequestFileResponse _self;
  final $Res Function(_PullRequestFileResponse) _then;

/// Create a copy of PullRequestFileResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filename = null,Object? status = null,Object? additions = null,Object? deletions = null,Object? patch = freezed,}) {
  return _then(_PullRequestFileResponse(
filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,additions: null == additions ? _self.additions : additions // ignore: cast_nullable_to_non_nullable
as int,deletions: null == deletions ? _self.deletions : deletions // ignore: cast_nullable_to_non_nullable
as int,patch: freezed == patch ? _self.patch : patch // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
