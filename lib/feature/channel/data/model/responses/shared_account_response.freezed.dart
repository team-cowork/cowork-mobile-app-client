// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shared_account_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SharedAccountResponse {

/// 없으면 fromJson 이 던진다.
 int get id;/// 서비스 종류. (예: GITHUB, CUSTOM)
 String? get provider;/// CUSTOM 서비스에 직접 적은 이름.
 String? get providerLabel;/// 화면에 보일 서비스 이름. 서버가 [providerLabel] 까지 따져 채운다.
 String? get displayName; String? get loginUrl; String? get accountIdentifier;/// 가린 비밀번호. 저장한 비밀번호가 없으면 null.
 String? get maskedCredential; bool get connectedViaOAuth;
/// Create a copy of SharedAccountResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedAccountResponseCopyWith<SharedAccountResponse> get copyWith => _$SharedAccountResponseCopyWithImpl<SharedAccountResponse>(this as SharedAccountResponse, _$identity);

  /// Serializes this SharedAccountResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedAccountResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerLabel, providerLabel) || other.providerLabel == providerLabel)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.loginUrl, loginUrl) || other.loginUrl == loginUrl)&&(identical(other.accountIdentifier, accountIdentifier) || other.accountIdentifier == accountIdentifier)&&(identical(other.maskedCredential, maskedCredential) || other.maskedCredential == maskedCredential)&&(identical(other.connectedViaOAuth, connectedViaOAuth) || other.connectedViaOAuth == connectedViaOAuth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,provider,providerLabel,displayName,loginUrl,accountIdentifier,maskedCredential,connectedViaOAuth);

@override
String toString() {
  return 'SharedAccountResponse(id: $id, provider: $provider, providerLabel: $providerLabel, displayName: $displayName, loginUrl: $loginUrl, accountIdentifier: $accountIdentifier, maskedCredential: $maskedCredential, connectedViaOAuth: $connectedViaOAuth)';
}


}

/// @nodoc
abstract mixin class $SharedAccountResponseCopyWith<$Res>  {
  factory $SharedAccountResponseCopyWith(SharedAccountResponse value, $Res Function(SharedAccountResponse) _then) = _$SharedAccountResponseCopyWithImpl;
@useResult
$Res call({
 int id, String? provider, String? providerLabel, String? displayName, String? loginUrl, String? accountIdentifier, String? maskedCredential, bool connectedViaOAuth
});




}
/// @nodoc
class _$SharedAccountResponseCopyWithImpl<$Res>
    implements $SharedAccountResponseCopyWith<$Res> {
  _$SharedAccountResponseCopyWithImpl(this._self, this._then);

  final SharedAccountResponse _self;
  final $Res Function(SharedAccountResponse) _then;

/// Create a copy of SharedAccountResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? provider = freezed,Object? providerLabel = freezed,Object? displayName = freezed,Object? loginUrl = freezed,Object? accountIdentifier = freezed,Object? maskedCredential = freezed,Object? connectedViaOAuth = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,providerLabel: freezed == providerLabel ? _self.providerLabel : providerLabel // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,loginUrl: freezed == loginUrl ? _self.loginUrl : loginUrl // ignore: cast_nullable_to_non_nullable
as String?,accountIdentifier: freezed == accountIdentifier ? _self.accountIdentifier : accountIdentifier // ignore: cast_nullable_to_non_nullable
as String?,maskedCredential: freezed == maskedCredential ? _self.maskedCredential : maskedCredential // ignore: cast_nullable_to_non_nullable
as String?,connectedViaOAuth: null == connectedViaOAuth ? _self.connectedViaOAuth : connectedViaOAuth // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SharedAccountResponse].
extension SharedAccountResponsePatterns on SharedAccountResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedAccountResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedAccountResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedAccountResponse value)  $default,){
final _that = this;
switch (_that) {
case _SharedAccountResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedAccountResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SharedAccountResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String? provider,  String? providerLabel,  String? displayName,  String? loginUrl,  String? accountIdentifier,  String? maskedCredential,  bool connectedViaOAuth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedAccountResponse() when $default != null:
return $default(_that.id,_that.provider,_that.providerLabel,_that.displayName,_that.loginUrl,_that.accountIdentifier,_that.maskedCredential,_that.connectedViaOAuth);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String? provider,  String? providerLabel,  String? displayName,  String? loginUrl,  String? accountIdentifier,  String? maskedCredential,  bool connectedViaOAuth)  $default,) {final _that = this;
switch (_that) {
case _SharedAccountResponse():
return $default(_that.id,_that.provider,_that.providerLabel,_that.displayName,_that.loginUrl,_that.accountIdentifier,_that.maskedCredential,_that.connectedViaOAuth);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String? provider,  String? providerLabel,  String? displayName,  String? loginUrl,  String? accountIdentifier,  String? maskedCredential,  bool connectedViaOAuth)?  $default,) {final _that = this;
switch (_that) {
case _SharedAccountResponse() when $default != null:
return $default(_that.id,_that.provider,_that.providerLabel,_that.displayName,_that.loginUrl,_that.accountIdentifier,_that.maskedCredential,_that.connectedViaOAuth);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SharedAccountResponse extends SharedAccountResponse {
  const _SharedAccountResponse({required this.id, this.provider, this.providerLabel, this.displayName, this.loginUrl, this.accountIdentifier, this.maskedCredential, this.connectedViaOAuth = false}): super._();
  factory _SharedAccountResponse.fromJson(Map<String, dynamic> json) => _$SharedAccountResponseFromJson(json);

/// 없으면 fromJson 이 던진다.
@override final  int id;
/// 서비스 종류. (예: GITHUB, CUSTOM)
@override final  String? provider;
/// CUSTOM 서비스에 직접 적은 이름.
@override final  String? providerLabel;
/// 화면에 보일 서비스 이름. 서버가 [providerLabel] 까지 따져 채운다.
@override final  String? displayName;
@override final  String? loginUrl;
@override final  String? accountIdentifier;
/// 가린 비밀번호. 저장한 비밀번호가 없으면 null.
@override final  String? maskedCredential;
@override@JsonKey() final  bool connectedViaOAuth;

/// Create a copy of SharedAccountResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedAccountResponseCopyWith<_SharedAccountResponse> get copyWith => __$SharedAccountResponseCopyWithImpl<_SharedAccountResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SharedAccountResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedAccountResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerLabel, providerLabel) || other.providerLabel == providerLabel)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.loginUrl, loginUrl) || other.loginUrl == loginUrl)&&(identical(other.accountIdentifier, accountIdentifier) || other.accountIdentifier == accountIdentifier)&&(identical(other.maskedCredential, maskedCredential) || other.maskedCredential == maskedCredential)&&(identical(other.connectedViaOAuth, connectedViaOAuth) || other.connectedViaOAuth == connectedViaOAuth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,provider,providerLabel,displayName,loginUrl,accountIdentifier,maskedCredential,connectedViaOAuth);

@override
String toString() {
  return 'SharedAccountResponse(id: $id, provider: $provider, providerLabel: $providerLabel, displayName: $displayName, loginUrl: $loginUrl, accountIdentifier: $accountIdentifier, maskedCredential: $maskedCredential, connectedViaOAuth: $connectedViaOAuth)';
}


}

/// @nodoc
abstract mixin class _$SharedAccountResponseCopyWith<$Res> implements $SharedAccountResponseCopyWith<$Res> {
  factory _$SharedAccountResponseCopyWith(_SharedAccountResponse value, $Res Function(_SharedAccountResponse) _then) = __$SharedAccountResponseCopyWithImpl;
@override @useResult
$Res call({
 int id, String? provider, String? providerLabel, String? displayName, String? loginUrl, String? accountIdentifier, String? maskedCredential, bool connectedViaOAuth
});




}
/// @nodoc
class __$SharedAccountResponseCopyWithImpl<$Res>
    implements _$SharedAccountResponseCopyWith<$Res> {
  __$SharedAccountResponseCopyWithImpl(this._self, this._then);

  final _SharedAccountResponse _self;
  final $Res Function(_SharedAccountResponse) _then;

/// Create a copy of SharedAccountResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? provider = freezed,Object? providerLabel = freezed,Object? displayName = freezed,Object? loginUrl = freezed,Object? accountIdentifier = freezed,Object? maskedCredential = freezed,Object? connectedViaOAuth = null,}) {
  return _then(_SharedAccountResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,providerLabel: freezed == providerLabel ? _self.providerLabel : providerLabel // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,loginUrl: freezed == loginUrl ? _self.loginUrl : loginUrl // ignore: cast_nullable_to_non_nullable
as String?,accountIdentifier: freezed == accountIdentifier ? _self.accountIdentifier : accountIdentifier // ignore: cast_nullable_to_non_nullable
as String?,maskedCredential: freezed == maskedCredential ? _self.maskedCredential : maskedCredential // ignore: cast_nullable_to_non_nullable
as String?,connectedViaOAuth: null == connectedViaOAuth ? _self.connectedViaOAuth : connectedViaOAuth // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
