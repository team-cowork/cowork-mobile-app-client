// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_install_url_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GithubInstallUrlResponse {

 String get installUrl;
/// Create a copy of GithubInstallUrlResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubInstallUrlResponseCopyWith<GithubInstallUrlResponse> get copyWith => _$GithubInstallUrlResponseCopyWithImpl<GithubInstallUrlResponse>(this as GithubInstallUrlResponse, _$identity);

  /// Serializes this GithubInstallUrlResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubInstallUrlResponse&&(identical(other.installUrl, installUrl) || other.installUrl == installUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,installUrl);

@override
String toString() {
  return 'GithubInstallUrlResponse(installUrl: $installUrl)';
}


}

/// @nodoc
abstract mixin class $GithubInstallUrlResponseCopyWith<$Res>  {
  factory $GithubInstallUrlResponseCopyWith(GithubInstallUrlResponse value, $Res Function(GithubInstallUrlResponse) _then) = _$GithubInstallUrlResponseCopyWithImpl;
@useResult
$Res call({
 String installUrl
});




}
/// @nodoc
class _$GithubInstallUrlResponseCopyWithImpl<$Res>
    implements $GithubInstallUrlResponseCopyWith<$Res> {
  _$GithubInstallUrlResponseCopyWithImpl(this._self, this._then);

  final GithubInstallUrlResponse _self;
  final $Res Function(GithubInstallUrlResponse) _then;

/// Create a copy of GithubInstallUrlResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? installUrl = null,}) {
  return _then(_self.copyWith(
installUrl: null == installUrl ? _self.installUrl : installUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubInstallUrlResponse].
extension GithubInstallUrlResponsePatterns on GithubInstallUrlResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubInstallUrlResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubInstallUrlResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubInstallUrlResponse value)  $default,){
final _that = this;
switch (_that) {
case _GithubInstallUrlResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubInstallUrlResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GithubInstallUrlResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String installUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubInstallUrlResponse() when $default != null:
return $default(_that.installUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String installUrl)  $default,) {final _that = this;
switch (_that) {
case _GithubInstallUrlResponse():
return $default(_that.installUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String installUrl)?  $default,) {final _that = this;
switch (_that) {
case _GithubInstallUrlResponse() when $default != null:
return $default(_that.installUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubInstallUrlResponse implements GithubInstallUrlResponse {
  const _GithubInstallUrlResponse({required this.installUrl});
  factory _GithubInstallUrlResponse.fromJson(Map<String, dynamic> json) => _$GithubInstallUrlResponseFromJson(json);

@override final  String installUrl;

/// Create a copy of GithubInstallUrlResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubInstallUrlResponseCopyWith<_GithubInstallUrlResponse> get copyWith => __$GithubInstallUrlResponseCopyWithImpl<_GithubInstallUrlResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubInstallUrlResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubInstallUrlResponse&&(identical(other.installUrl, installUrl) || other.installUrl == installUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,installUrl);

@override
String toString() {
  return 'GithubInstallUrlResponse(installUrl: $installUrl)';
}


}

/// @nodoc
abstract mixin class _$GithubInstallUrlResponseCopyWith<$Res> implements $GithubInstallUrlResponseCopyWith<$Res> {
  factory _$GithubInstallUrlResponseCopyWith(_GithubInstallUrlResponse value, $Res Function(_GithubInstallUrlResponse) _then) = __$GithubInstallUrlResponseCopyWithImpl;
@override @useResult
$Res call({
 String installUrl
});




}
/// @nodoc
class __$GithubInstallUrlResponseCopyWithImpl<$Res>
    implements _$GithubInstallUrlResponseCopyWith<$Res> {
  __$GithubInstallUrlResponseCopyWithImpl(this._self, this._then);

  final _GithubInstallUrlResponse _self;
  final $Res Function(_GithubInstallUrlResponse) _then;

/// Create a copy of GithubInstallUrlResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? installUrl = null,}) {
  return _then(_GithubInstallUrlResponse(
installUrl: null == installUrl ? _self.installUrl : installUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
