// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_join_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceJoinResponse {

 String get token;@JsonKey(name: 'livekit_url') String get livekitUrl; String get sessionId;/// 마이크 송출 bps. null 이면 LiveKit 기본값을 쓴다.
 int? get bitrate;
/// Create a copy of VoiceJoinResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceJoinResponseCopyWith<VoiceJoinResponse> get copyWith => _$VoiceJoinResponseCopyWithImpl<VoiceJoinResponse>(this as VoiceJoinResponse, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceJoinResponse&&(identical(other.token, token) || other.token == token)&&(identical(other.livekitUrl, livekitUrl) || other.livekitUrl == livekitUrl)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.bitrate, bitrate) || other.bitrate == bitrate));
}


@override
int get hashCode => Object.hash(runtimeType,token,livekitUrl,sessionId,bitrate);

@override
String toString() {
  return 'VoiceJoinResponse(token: $token, livekitUrl: $livekitUrl, sessionId: $sessionId, bitrate: $bitrate)';
}


}

/// @nodoc
abstract mixin class $VoiceJoinResponseCopyWith<$Res>  {
  factory $VoiceJoinResponseCopyWith(VoiceJoinResponse value, $Res Function(VoiceJoinResponse) _then) = _$VoiceJoinResponseCopyWithImpl;
@useResult
$Res call({
 String token,@JsonKey(name: 'livekit_url') String livekitUrl, String sessionId, int? bitrate
});




}
/// @nodoc
class _$VoiceJoinResponseCopyWithImpl<$Res>
    implements $VoiceJoinResponseCopyWith<$Res> {
  _$VoiceJoinResponseCopyWithImpl(this._self, this._then);

  final VoiceJoinResponse _self;
  final $Res Function(VoiceJoinResponse) _then;

/// Create a copy of VoiceJoinResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? token = null,Object? livekitUrl = null,Object? sessionId = null,Object? bitrate = freezed,}) {
  return _then(_self.copyWith(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,livekitUrl: null == livekitUrl ? _self.livekitUrl : livekitUrl // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [VoiceJoinResponse].
extension VoiceJoinResponsePatterns on VoiceJoinResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceJoinResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceJoinResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceJoinResponse value)  $default,){
final _that = this;
switch (_that) {
case _VoiceJoinResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceJoinResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceJoinResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String token, @JsonKey(name: 'livekit_url')  String livekitUrl,  String sessionId,  int? bitrate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceJoinResponse() when $default != null:
return $default(_that.token,_that.livekitUrl,_that.sessionId,_that.bitrate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String token, @JsonKey(name: 'livekit_url')  String livekitUrl,  String sessionId,  int? bitrate)  $default,) {final _that = this;
switch (_that) {
case _VoiceJoinResponse():
return $default(_that.token,_that.livekitUrl,_that.sessionId,_that.bitrate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String token, @JsonKey(name: 'livekit_url')  String livekitUrl,  String sessionId,  int? bitrate)?  $default,) {final _that = this;
switch (_that) {
case _VoiceJoinResponse() when $default != null:
return $default(_that.token,_that.livekitUrl,_that.sessionId,_that.bitrate);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _VoiceJoinResponse implements VoiceJoinResponse {
  const _VoiceJoinResponse({this.token = '', @JsonKey(name: 'livekit_url') this.livekitUrl = '', this.sessionId = '', this.bitrate});
  

@override@JsonKey() final  String token;
@override@JsonKey(name: 'livekit_url') final  String livekitUrl;
@override@JsonKey() final  String sessionId;
/// 마이크 송출 bps. null 이면 LiveKit 기본값을 쓴다.
@override final  int? bitrate;

/// Create a copy of VoiceJoinResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceJoinResponseCopyWith<_VoiceJoinResponse> get copyWith => __$VoiceJoinResponseCopyWithImpl<_VoiceJoinResponse>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceJoinResponse&&(identical(other.token, token) || other.token == token)&&(identical(other.livekitUrl, livekitUrl) || other.livekitUrl == livekitUrl)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.bitrate, bitrate) || other.bitrate == bitrate));
}


@override
int get hashCode => Object.hash(runtimeType,token,livekitUrl,sessionId,bitrate);

@override
String toString() {
  return 'VoiceJoinResponse(token: $token, livekitUrl: $livekitUrl, sessionId: $sessionId, bitrate: $bitrate)';
}


}

/// @nodoc
abstract mixin class _$VoiceJoinResponseCopyWith<$Res> implements $VoiceJoinResponseCopyWith<$Res> {
  factory _$VoiceJoinResponseCopyWith(_VoiceJoinResponse value, $Res Function(_VoiceJoinResponse) _then) = __$VoiceJoinResponseCopyWithImpl;
@override @useResult
$Res call({
 String token,@JsonKey(name: 'livekit_url') String livekitUrl, String sessionId, int? bitrate
});




}
/// @nodoc
class __$VoiceJoinResponseCopyWithImpl<$Res>
    implements _$VoiceJoinResponseCopyWith<$Res> {
  __$VoiceJoinResponseCopyWithImpl(this._self, this._then);

  final _VoiceJoinResponse _self;
  final $Res Function(_VoiceJoinResponse) _then;

/// Create a copy of VoiceJoinResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? token = null,Object? livekitUrl = null,Object? sessionId = null,Object? bitrate = freezed,}) {
  return _then(_VoiceJoinResponse(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,livekitUrl: null == livekitUrl ? _self.livekitUrl : livekitUrl // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
