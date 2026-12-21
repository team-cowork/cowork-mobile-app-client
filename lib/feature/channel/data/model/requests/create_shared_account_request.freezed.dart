// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_shared_account_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreateSharedAccountRequest {

/// 서비스 종류. (예: GITHUB, CUSTOM)
 String get provider;/// CUSTOM 서비스의 이름.
 String? get providerLabel;/// 로그인 아이디(이메일·사용자 이름).
 String? get accountIdentifier;/// 비밀번호 또는 API 키. 서버가 암호화해 저장한다.
 String? get credential;
/// Create a copy of CreateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateSharedAccountRequestCopyWith<CreateSharedAccountRequest> get copyWith => _$CreateSharedAccountRequestCopyWithImpl<CreateSharedAccountRequest>(this as CreateSharedAccountRequest, _$identity);

  /// Serializes this CreateSharedAccountRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateSharedAccountRequest&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerLabel, providerLabel) || other.providerLabel == providerLabel)&&(identical(other.accountIdentifier, accountIdentifier) || other.accountIdentifier == accountIdentifier)&&(identical(other.credential, credential) || other.credential == credential));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,provider,providerLabel,accountIdentifier,credential);

@override
String toString() {
  return 'CreateSharedAccountRequest(provider: $provider, providerLabel: $providerLabel, accountIdentifier: $accountIdentifier, credential: $credential)';
}


}

/// @nodoc
abstract mixin class $CreateSharedAccountRequestCopyWith<$Res>  {
  factory $CreateSharedAccountRequestCopyWith(CreateSharedAccountRequest value, $Res Function(CreateSharedAccountRequest) _then) = _$CreateSharedAccountRequestCopyWithImpl;
@useResult
$Res call({
 String provider, String? providerLabel, String? accountIdentifier, String? credential
});




}
/// @nodoc
class _$CreateSharedAccountRequestCopyWithImpl<$Res>
    implements $CreateSharedAccountRequestCopyWith<$Res> {
  _$CreateSharedAccountRequestCopyWithImpl(this._self, this._then);

  final CreateSharedAccountRequest _self;
  final $Res Function(CreateSharedAccountRequest) _then;

/// Create a copy of CreateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? providerLabel = freezed,Object? accountIdentifier = freezed,Object? credential = freezed,}) {
  return _then(_self.copyWith(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,providerLabel: freezed == providerLabel ? _self.providerLabel : providerLabel // ignore: cast_nullable_to_non_nullable
as String?,accountIdentifier: freezed == accountIdentifier ? _self.accountIdentifier : accountIdentifier // ignore: cast_nullable_to_non_nullable
as String?,credential: freezed == credential ? _self.credential : credential // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateSharedAccountRequest].
extension CreateSharedAccountRequestPatterns on CreateSharedAccountRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateSharedAccountRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateSharedAccountRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateSharedAccountRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateSharedAccountRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateSharedAccountRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateSharedAccountRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String provider,  String? providerLabel,  String? accountIdentifier,  String? credential)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateSharedAccountRequest() when $default != null:
return $default(_that.provider,_that.providerLabel,_that.accountIdentifier,_that.credential);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String provider,  String? providerLabel,  String? accountIdentifier,  String? credential)  $default,) {final _that = this;
switch (_that) {
case _CreateSharedAccountRequest():
return $default(_that.provider,_that.providerLabel,_that.accountIdentifier,_that.credential);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String provider,  String? providerLabel,  String? accountIdentifier,  String? credential)?  $default,) {final _that = this;
switch (_that) {
case _CreateSharedAccountRequest() when $default != null:
return $default(_that.provider,_that.providerLabel,_that.accountIdentifier,_that.credential);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _CreateSharedAccountRequest implements CreateSharedAccountRequest {
  const _CreateSharedAccountRequest({required this.provider, this.providerLabel, this.accountIdentifier, this.credential});
  

/// 서비스 종류. (예: GITHUB, CUSTOM)
@override final  String provider;
/// CUSTOM 서비스의 이름.
@override final  String? providerLabel;
/// 로그인 아이디(이메일·사용자 이름).
@override final  String? accountIdentifier;
/// 비밀번호 또는 API 키. 서버가 암호화해 저장한다.
@override final  String? credential;

/// Create a copy of CreateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateSharedAccountRequestCopyWith<_CreateSharedAccountRequest> get copyWith => __$CreateSharedAccountRequestCopyWithImpl<_CreateSharedAccountRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateSharedAccountRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateSharedAccountRequest&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerLabel, providerLabel) || other.providerLabel == providerLabel)&&(identical(other.accountIdentifier, accountIdentifier) || other.accountIdentifier == accountIdentifier)&&(identical(other.credential, credential) || other.credential == credential));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,provider,providerLabel,accountIdentifier,credential);

@override
String toString() {
  return 'CreateSharedAccountRequest(provider: $provider, providerLabel: $providerLabel, accountIdentifier: $accountIdentifier, credential: $credential)';
}


}

/// @nodoc
abstract mixin class _$CreateSharedAccountRequestCopyWith<$Res> implements $CreateSharedAccountRequestCopyWith<$Res> {
  factory _$CreateSharedAccountRequestCopyWith(_CreateSharedAccountRequest value, $Res Function(_CreateSharedAccountRequest) _then) = __$CreateSharedAccountRequestCopyWithImpl;
@override @useResult
$Res call({
 String provider, String? providerLabel, String? accountIdentifier, String? credential
});




}
/// @nodoc
class __$CreateSharedAccountRequestCopyWithImpl<$Res>
    implements _$CreateSharedAccountRequestCopyWith<$Res> {
  __$CreateSharedAccountRequestCopyWithImpl(this._self, this._then);

  final _CreateSharedAccountRequest _self;
  final $Res Function(_CreateSharedAccountRequest) _then;

/// Create a copy of CreateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? providerLabel = freezed,Object? accountIdentifier = freezed,Object? credential = freezed,}) {
  return _then(_CreateSharedAccountRequest(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,providerLabel: freezed == providerLabel ? _self.providerLabel : providerLabel // ignore: cast_nullable_to_non_nullable
as String?,accountIdentifier: freezed == accountIdentifier ? _self.accountIdentifier : accountIdentifier // ignore: cast_nullable_to_non_nullable
as String?,credential: freezed == credential ? _self.credential : credential // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
