// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_shared_account_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UpdateSharedAccountRequest {

 String? get accountIdentifier;/// 새 비밀번호 또는 API 키.
 String? get credential;/// CUSTOM 서비스의 새 이름.
 String? get providerLabel;
/// Create a copy of UpdateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateSharedAccountRequestCopyWith<UpdateSharedAccountRequest> get copyWith => _$UpdateSharedAccountRequestCopyWithImpl<UpdateSharedAccountRequest>(this as UpdateSharedAccountRequest, _$identity);

  /// Serializes this UpdateSharedAccountRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateSharedAccountRequest&&(identical(other.accountIdentifier, accountIdentifier) || other.accountIdentifier == accountIdentifier)&&(identical(other.credential, credential) || other.credential == credential)&&(identical(other.providerLabel, providerLabel) || other.providerLabel == providerLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accountIdentifier,credential,providerLabel);

@override
String toString() {
  return 'UpdateSharedAccountRequest(accountIdentifier: $accountIdentifier, credential: $credential, providerLabel: $providerLabel)';
}


}

/// @nodoc
abstract mixin class $UpdateSharedAccountRequestCopyWith<$Res>  {
  factory $UpdateSharedAccountRequestCopyWith(UpdateSharedAccountRequest value, $Res Function(UpdateSharedAccountRequest) _then) = _$UpdateSharedAccountRequestCopyWithImpl;
@useResult
$Res call({
 String? accountIdentifier, String? credential, String? providerLabel
});




}
/// @nodoc
class _$UpdateSharedAccountRequestCopyWithImpl<$Res>
    implements $UpdateSharedAccountRequestCopyWith<$Res> {
  _$UpdateSharedAccountRequestCopyWithImpl(this._self, this._then);

  final UpdateSharedAccountRequest _self;
  final $Res Function(UpdateSharedAccountRequest) _then;

/// Create a copy of UpdateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountIdentifier = freezed,Object? credential = freezed,Object? providerLabel = freezed,}) {
  return _then(_self.copyWith(
accountIdentifier: freezed == accountIdentifier ? _self.accountIdentifier : accountIdentifier // ignore: cast_nullable_to_non_nullable
as String?,credential: freezed == credential ? _self.credential : credential // ignore: cast_nullable_to_non_nullable
as String?,providerLabel: freezed == providerLabel ? _self.providerLabel : providerLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateSharedAccountRequest].
extension UpdateSharedAccountRequestPatterns on UpdateSharedAccountRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateSharedAccountRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateSharedAccountRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateSharedAccountRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateSharedAccountRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateSharedAccountRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateSharedAccountRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? accountIdentifier,  String? credential,  String? providerLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateSharedAccountRequest() when $default != null:
return $default(_that.accountIdentifier,_that.credential,_that.providerLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? accountIdentifier,  String? credential,  String? providerLabel)  $default,) {final _that = this;
switch (_that) {
case _UpdateSharedAccountRequest():
return $default(_that.accountIdentifier,_that.credential,_that.providerLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? accountIdentifier,  String? credential,  String? providerLabel)?  $default,) {final _that = this;
switch (_that) {
case _UpdateSharedAccountRequest() when $default != null:
return $default(_that.accountIdentifier,_that.credential,_that.providerLabel);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _UpdateSharedAccountRequest implements UpdateSharedAccountRequest {
  const _UpdateSharedAccountRequest({this.accountIdentifier, this.credential, this.providerLabel});
  

@override final  String? accountIdentifier;
/// 새 비밀번호 또는 API 키.
@override final  String? credential;
/// CUSTOM 서비스의 새 이름.
@override final  String? providerLabel;

/// Create a copy of UpdateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateSharedAccountRequestCopyWith<_UpdateSharedAccountRequest> get copyWith => __$UpdateSharedAccountRequestCopyWithImpl<_UpdateSharedAccountRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateSharedAccountRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateSharedAccountRequest&&(identical(other.accountIdentifier, accountIdentifier) || other.accountIdentifier == accountIdentifier)&&(identical(other.credential, credential) || other.credential == credential)&&(identical(other.providerLabel, providerLabel) || other.providerLabel == providerLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accountIdentifier,credential,providerLabel);

@override
String toString() {
  return 'UpdateSharedAccountRequest(accountIdentifier: $accountIdentifier, credential: $credential, providerLabel: $providerLabel)';
}


}

/// @nodoc
abstract mixin class _$UpdateSharedAccountRequestCopyWith<$Res> implements $UpdateSharedAccountRequestCopyWith<$Res> {
  factory _$UpdateSharedAccountRequestCopyWith(_UpdateSharedAccountRequest value, $Res Function(_UpdateSharedAccountRequest) _then) = __$UpdateSharedAccountRequestCopyWithImpl;
@override @useResult
$Res call({
 String? accountIdentifier, String? credential, String? providerLabel
});




}
/// @nodoc
class __$UpdateSharedAccountRequestCopyWithImpl<$Res>
    implements _$UpdateSharedAccountRequestCopyWith<$Res> {
  __$UpdateSharedAccountRequestCopyWithImpl(this._self, this._then);

  final _UpdateSharedAccountRequest _self;
  final $Res Function(_UpdateSharedAccountRequest) _then;

/// Create a copy of UpdateSharedAccountRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountIdentifier = freezed,Object? credential = freezed,Object? providerLabel = freezed,}) {
  return _then(_UpdateSharedAccountRequest(
accountIdentifier: freezed == accountIdentifier ? _self.accountIdentifier : accountIdentifier // ignore: cast_nullable_to_non_nullable
as String?,credential: freezed == credential ? _self.credential : credential // ignore: cast_nullable_to_non_nullable
as String?,providerLabel: freezed == providerLabel ? _self.providerLabel : providerLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
