// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connect_github_repo_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectGithubRepoRequest {

 String get githubRepoUrl;
/// Create a copy of ConnectGithubRepoRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectGithubRepoRequestCopyWith<ConnectGithubRepoRequest> get copyWith => _$ConnectGithubRepoRequestCopyWithImpl<ConnectGithubRepoRequest>(this as ConnectGithubRepoRequest, _$identity);

  /// Serializes this ConnectGithubRepoRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectGithubRepoRequest&&(identical(other.githubRepoUrl, githubRepoUrl) || other.githubRepoUrl == githubRepoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,githubRepoUrl);

@override
String toString() {
  return 'ConnectGithubRepoRequest(githubRepoUrl: $githubRepoUrl)';
}


}

/// @nodoc
abstract mixin class $ConnectGithubRepoRequestCopyWith<$Res>  {
  factory $ConnectGithubRepoRequestCopyWith(ConnectGithubRepoRequest value, $Res Function(ConnectGithubRepoRequest) _then) = _$ConnectGithubRepoRequestCopyWithImpl;
@useResult
$Res call({
 String githubRepoUrl
});




}
/// @nodoc
class _$ConnectGithubRepoRequestCopyWithImpl<$Res>
    implements $ConnectGithubRepoRequestCopyWith<$Res> {
  _$ConnectGithubRepoRequestCopyWithImpl(this._self, this._then);

  final ConnectGithubRepoRequest _self;
  final $Res Function(ConnectGithubRepoRequest) _then;

/// Create a copy of ConnectGithubRepoRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? githubRepoUrl = null,}) {
  return _then(_self.copyWith(
githubRepoUrl: null == githubRepoUrl ? _self.githubRepoUrl : githubRepoUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ConnectGithubRepoRequest].
extension ConnectGithubRepoRequestPatterns on ConnectGithubRepoRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConnectGithubRepoRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConnectGithubRepoRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConnectGithubRepoRequest value)  $default,){
final _that = this;
switch (_that) {
case _ConnectGithubRepoRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConnectGithubRepoRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ConnectGithubRepoRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String githubRepoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConnectGithubRepoRequest() when $default != null:
return $default(_that.githubRepoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String githubRepoUrl)  $default,) {final _that = this;
switch (_that) {
case _ConnectGithubRepoRequest():
return $default(_that.githubRepoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String githubRepoUrl)?  $default,) {final _that = this;
switch (_that) {
case _ConnectGithubRepoRequest() when $default != null:
return $default(_that.githubRepoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _ConnectGithubRepoRequest implements ConnectGithubRepoRequest {
  const _ConnectGithubRepoRequest({required this.githubRepoUrl});
  

@override final  String githubRepoUrl;

/// Create a copy of ConnectGithubRepoRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectGithubRepoRequestCopyWith<_ConnectGithubRepoRequest> get copyWith => __$ConnectGithubRepoRequestCopyWithImpl<_ConnectGithubRepoRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConnectGithubRepoRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectGithubRepoRequest&&(identical(other.githubRepoUrl, githubRepoUrl) || other.githubRepoUrl == githubRepoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,githubRepoUrl);

@override
String toString() {
  return 'ConnectGithubRepoRequest(githubRepoUrl: $githubRepoUrl)';
}


}

/// @nodoc
abstract mixin class _$ConnectGithubRepoRequestCopyWith<$Res> implements $ConnectGithubRepoRequestCopyWith<$Res> {
  factory _$ConnectGithubRepoRequestCopyWith(_ConnectGithubRepoRequest value, $Res Function(_ConnectGithubRepoRequest) _then) = __$ConnectGithubRepoRequestCopyWithImpl;
@override @useResult
$Res call({
 String githubRepoUrl
});




}
/// @nodoc
class __$ConnectGithubRepoRequestCopyWithImpl<$Res>
    implements _$ConnectGithubRepoRequestCopyWith<$Res> {
  __$ConnectGithubRepoRequestCopyWithImpl(this._self, this._then);

  final _ConnectGithubRepoRequest _self;
  final $Res Function(_ConnectGithubRepoRequest) _then;

/// Create a copy of ConnectGithubRepoRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? githubRepoUrl = null,}) {
  return _then(_ConnectGithubRepoRequest(
githubRepoUrl: null == githubRepoUrl ? _self.githubRepoUrl : githubRepoUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
