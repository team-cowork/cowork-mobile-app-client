// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_repo_summary_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GithubRepoSummaryResponse {

/// `owner/repo`.
 String get fullName;/// 연결 요청에 그대로 보내는 저장소 주소.
 String get htmlUrl;@JsonKey(name: 'private') bool get isPrivate;
/// Create a copy of GithubRepoSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoSummaryResponseCopyWith<GithubRepoSummaryResponse> get copyWith => _$GithubRepoSummaryResponseCopyWithImpl<GithubRepoSummaryResponse>(this as GithubRepoSummaryResponse, _$identity);

  /// Serializes this GithubRepoSummaryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepoSummaryResponse&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fullName,htmlUrl,isPrivate);

@override
String toString() {
  return 'GithubRepoSummaryResponse(fullName: $fullName, htmlUrl: $htmlUrl, isPrivate: $isPrivate)';
}


}

/// @nodoc
abstract mixin class $GithubRepoSummaryResponseCopyWith<$Res>  {
  factory $GithubRepoSummaryResponseCopyWith(GithubRepoSummaryResponse value, $Res Function(GithubRepoSummaryResponse) _then) = _$GithubRepoSummaryResponseCopyWithImpl;
@useResult
$Res call({
 String fullName, String htmlUrl,@JsonKey(name: 'private') bool isPrivate
});




}
/// @nodoc
class _$GithubRepoSummaryResponseCopyWithImpl<$Res>
    implements $GithubRepoSummaryResponseCopyWith<$Res> {
  _$GithubRepoSummaryResponseCopyWithImpl(this._self, this._then);

  final GithubRepoSummaryResponse _self;
  final $Res Function(GithubRepoSummaryResponse) _then;

/// Create a copy of GithubRepoSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? htmlUrl = null,Object? isPrivate = null,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubRepoSummaryResponse].
extension GithubRepoSummaryResponsePatterns on GithubRepoSummaryResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepoSummaryResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepoSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepoSummaryResponse value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepoSummaryResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepoSummaryResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepoSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String htmlUrl, @JsonKey(name: 'private')  bool isPrivate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepoSummaryResponse() when $default != null:
return $default(_that.fullName,_that.htmlUrl,_that.isPrivate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String htmlUrl, @JsonKey(name: 'private')  bool isPrivate)  $default,) {final _that = this;
switch (_that) {
case _GithubRepoSummaryResponse():
return $default(_that.fullName,_that.htmlUrl,_that.isPrivate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String htmlUrl, @JsonKey(name: 'private')  bool isPrivate)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepoSummaryResponse() when $default != null:
return $default(_that.fullName,_that.htmlUrl,_that.isPrivate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubRepoSummaryResponse implements GithubRepoSummaryResponse {
  const _GithubRepoSummaryResponse({required this.fullName, required this.htmlUrl, @JsonKey(name: 'private') this.isPrivate = false});
  factory _GithubRepoSummaryResponse.fromJson(Map<String, dynamic> json) => _$GithubRepoSummaryResponseFromJson(json);

/// `owner/repo`.
@override final  String fullName;
/// 연결 요청에 그대로 보내는 저장소 주소.
@override final  String htmlUrl;
@override@JsonKey(name: 'private') final  bool isPrivate;

/// Create a copy of GithubRepoSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoSummaryResponseCopyWith<_GithubRepoSummaryResponse> get copyWith => __$GithubRepoSummaryResponseCopyWithImpl<_GithubRepoSummaryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubRepoSummaryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepoSummaryResponse&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fullName,htmlUrl,isPrivate);

@override
String toString() {
  return 'GithubRepoSummaryResponse(fullName: $fullName, htmlUrl: $htmlUrl, isPrivate: $isPrivate)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoSummaryResponseCopyWith<$Res> implements $GithubRepoSummaryResponseCopyWith<$Res> {
  factory _$GithubRepoSummaryResponseCopyWith(_GithubRepoSummaryResponse value, $Res Function(_GithubRepoSummaryResponse) _then) = __$GithubRepoSummaryResponseCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String htmlUrl,@JsonKey(name: 'private') bool isPrivate
});




}
/// @nodoc
class __$GithubRepoSummaryResponseCopyWithImpl<$Res>
    implements _$GithubRepoSummaryResponseCopyWith<$Res> {
  __$GithubRepoSummaryResponseCopyWithImpl(this._self, this._then);

  final _GithubRepoSummaryResponse _self;
  final $Res Function(_GithubRepoSummaryResponse) _then;

/// Create a copy of GithubRepoSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? htmlUrl = null,Object? isPrivate = null,}) {
  return _then(_GithubRepoSummaryResponse(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
