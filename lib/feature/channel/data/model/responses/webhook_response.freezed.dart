// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'webhook_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WebhookResponse {

/// 관리 요청(수정·삭제)에 쓰는 id. 없으면 fromJson 이 던진다.
 int get id; String get name; String? get avatarUrl; bool get isActive; bool get isSecure;/// 서명이 붙은 수신 경로(`/api/chat/...`). 게이트웨이 주소 뒤에 붙이면 실행 URL 이다.
 String get executionPath;/// 보안 모드 비밀키. 생성·보안 모드 켜기 응답에만 있고 조회·수정 응답은 null.
 String? get token;
/// Create a copy of WebhookResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WebhookResponseCopyWith<WebhookResponse> get copyWith => _$WebhookResponseCopyWithImpl<WebhookResponse>(this as WebhookResponse, _$identity);

  /// Serializes this WebhookResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WebhookResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isSecure, isSecure) || other.isSecure == isSecure)&&(identical(other.executionPath, executionPath) || other.executionPath == executionPath)&&(identical(other.token, token) || other.token == token));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,avatarUrl,isActive,isSecure,executionPath,token);

@override
String toString() {
  return 'WebhookResponse(id: $id, name: $name, avatarUrl: $avatarUrl, isActive: $isActive, isSecure: $isSecure, executionPath: $executionPath, token: $token)';
}


}

/// @nodoc
abstract mixin class $WebhookResponseCopyWith<$Res>  {
  factory $WebhookResponseCopyWith(WebhookResponse value, $Res Function(WebhookResponse) _then) = _$WebhookResponseCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? avatarUrl, bool isActive, bool isSecure, String executionPath, String? token
});




}
/// @nodoc
class _$WebhookResponseCopyWithImpl<$Res>
    implements $WebhookResponseCopyWith<$Res> {
  _$WebhookResponseCopyWithImpl(this._self, this._then);

  final WebhookResponse _self;
  final $Res Function(WebhookResponse) _then;

/// Create a copy of WebhookResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? avatarUrl = freezed,Object? isActive = null,Object? isSecure = null,Object? executionPath = null,Object? token = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isSecure: null == isSecure ? _self.isSecure : isSecure // ignore: cast_nullable_to_non_nullable
as bool,executionPath: null == executionPath ? _self.executionPath : executionPath // ignore: cast_nullable_to_non_nullable
as String,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WebhookResponse].
extension WebhookResponsePatterns on WebhookResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WebhookResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WebhookResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WebhookResponse value)  $default,){
final _that = this;
switch (_that) {
case _WebhookResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WebhookResponse value)?  $default,){
final _that = this;
switch (_that) {
case _WebhookResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? avatarUrl,  bool isActive,  bool isSecure,  String executionPath,  String? token)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WebhookResponse() when $default != null:
return $default(_that.id,_that.name,_that.avatarUrl,_that.isActive,_that.isSecure,_that.executionPath,_that.token);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? avatarUrl,  bool isActive,  bool isSecure,  String executionPath,  String? token)  $default,) {final _that = this;
switch (_that) {
case _WebhookResponse():
return $default(_that.id,_that.name,_that.avatarUrl,_that.isActive,_that.isSecure,_that.executionPath,_that.token);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? avatarUrl,  bool isActive,  bool isSecure,  String executionPath,  String? token)?  $default,) {final _that = this;
switch (_that) {
case _WebhookResponse() when $default != null:
return $default(_that.id,_that.name,_that.avatarUrl,_that.isActive,_that.isSecure,_that.executionPath,_that.token);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WebhookResponse extends WebhookResponse {
  const _WebhookResponse({required this.id, this.name = '', this.avatarUrl, this.isActive = true, this.isSecure = false, this.executionPath = '', this.token}): super._();
  factory _WebhookResponse.fromJson(Map<String, dynamic> json) => _$WebhookResponseFromJson(json);

/// 관리 요청(수정·삭제)에 쓰는 id. 없으면 fromJson 이 던진다.
@override final  int id;
@override@JsonKey() final  String name;
@override final  String? avatarUrl;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  bool isSecure;
/// 서명이 붙은 수신 경로(`/api/chat/...`). 게이트웨이 주소 뒤에 붙이면 실행 URL 이다.
@override@JsonKey() final  String executionPath;
/// 보안 모드 비밀키. 생성·보안 모드 켜기 응답에만 있고 조회·수정 응답은 null.
@override final  String? token;

/// Create a copy of WebhookResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WebhookResponseCopyWith<_WebhookResponse> get copyWith => __$WebhookResponseCopyWithImpl<_WebhookResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WebhookResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WebhookResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isSecure, isSecure) || other.isSecure == isSecure)&&(identical(other.executionPath, executionPath) || other.executionPath == executionPath)&&(identical(other.token, token) || other.token == token));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,avatarUrl,isActive,isSecure,executionPath,token);

@override
String toString() {
  return 'WebhookResponse(id: $id, name: $name, avatarUrl: $avatarUrl, isActive: $isActive, isSecure: $isSecure, executionPath: $executionPath, token: $token)';
}


}

/// @nodoc
abstract mixin class _$WebhookResponseCopyWith<$Res> implements $WebhookResponseCopyWith<$Res> {
  factory _$WebhookResponseCopyWith(_WebhookResponse value, $Res Function(_WebhookResponse) _then) = __$WebhookResponseCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? avatarUrl, bool isActive, bool isSecure, String executionPath, String? token
});




}
/// @nodoc
class __$WebhookResponseCopyWithImpl<$Res>
    implements _$WebhookResponseCopyWith<$Res> {
  __$WebhookResponseCopyWithImpl(this._self, this._then);

  final _WebhookResponse _self;
  final $Res Function(_WebhookResponse) _then;

/// Create a copy of WebhookResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? avatarUrl = freezed,Object? isActive = null,Object? isSecure = null,Object? executionPath = null,Object? token = freezed,}) {
  return _then(_WebhookResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isSecure: null == isSecure ? _self.isSecure : isSecure // ignore: cast_nullable_to_non_nullable
as bool,executionPath: null == executionPath ? _self.executionPath : executionPath // ignore: cast_nullable_to_non_nullable
as String,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
