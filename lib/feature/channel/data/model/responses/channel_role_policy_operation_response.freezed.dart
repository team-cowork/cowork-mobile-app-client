// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_role_policy_operation_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelRolePolicyOperationResponse {

 String get operationId;/// `PENDING` / `PROCESSING` / `SUCCEEDED` / `FAILED`.
 String get status;/// 설정이 성공하면 저장된 정책. 삭제나 실패면 null.
 Map<String, bool>? get permissions;/// 실패했을 때 서버가 준 사유. 사용자에게 그대로 보여 준다.
 String? get errorMessage;
/// Create a copy of ChannelRolePolicyOperationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelRolePolicyOperationResponseCopyWith<ChannelRolePolicyOperationResponse> get copyWith => _$ChannelRolePolicyOperationResponseCopyWithImpl<ChannelRolePolicyOperationResponse>(this as ChannelRolePolicyOperationResponse, _$identity);

  /// Serializes this ChannelRolePolicyOperationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelRolePolicyOperationResponse&&(identical(other.operationId, operationId) || other.operationId == operationId)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.permissions, permissions)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,operationId,status,const DeepCollectionEquality().hash(permissions),errorMessage);

@override
String toString() {
  return 'ChannelRolePolicyOperationResponse(operationId: $operationId, status: $status, permissions: $permissions, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $ChannelRolePolicyOperationResponseCopyWith<$Res>  {
  factory $ChannelRolePolicyOperationResponseCopyWith(ChannelRolePolicyOperationResponse value, $Res Function(ChannelRolePolicyOperationResponse) _then) = _$ChannelRolePolicyOperationResponseCopyWithImpl;
@useResult
$Res call({
 String operationId, String status, Map<String, bool>? permissions, String? errorMessage
});




}
/// @nodoc
class _$ChannelRolePolicyOperationResponseCopyWithImpl<$Res>
    implements $ChannelRolePolicyOperationResponseCopyWith<$Res> {
  _$ChannelRolePolicyOperationResponseCopyWithImpl(this._self, this._then);

  final ChannelRolePolicyOperationResponse _self;
  final $Res Function(ChannelRolePolicyOperationResponse) _then;

/// Create a copy of ChannelRolePolicyOperationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? operationId = null,Object? status = null,Object? permissions = freezed,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChannelRolePolicyOperationResponse].
extension ChannelRolePolicyOperationResponsePatterns on ChannelRolePolicyOperationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChannelRolePolicyOperationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChannelRolePolicyOperationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChannelRolePolicyOperationResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChannelRolePolicyOperationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChannelRolePolicyOperationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChannelRolePolicyOperationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String operationId,  String status,  Map<String, bool>? permissions,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChannelRolePolicyOperationResponse() when $default != null:
return $default(_that.operationId,_that.status,_that.permissions,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String operationId,  String status,  Map<String, bool>? permissions,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _ChannelRolePolicyOperationResponse():
return $default(_that.operationId,_that.status,_that.permissions,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String operationId,  String status,  Map<String, bool>? permissions,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _ChannelRolePolicyOperationResponse() when $default != null:
return $default(_that.operationId,_that.status,_that.permissions,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChannelRolePolicyOperationResponse extends ChannelRolePolicyOperationResponse {
  const _ChannelRolePolicyOperationResponse({required this.operationId, this.status = 'PENDING', final  Map<String, bool>? permissions, this.errorMessage}): _permissions = permissions,super._();
  factory _ChannelRolePolicyOperationResponse.fromJson(Map<String, dynamic> json) => _$ChannelRolePolicyOperationResponseFromJson(json);

@override final  String operationId;
/// `PENDING` / `PROCESSING` / `SUCCEEDED` / `FAILED`.
@override@JsonKey() final  String status;
/// 설정이 성공하면 저장된 정책. 삭제나 실패면 null.
 final  Map<String, bool>? _permissions;
/// 설정이 성공하면 저장된 정책. 삭제나 실패면 null.
@override Map<String, bool>? get permissions {
  final value = _permissions;
  if (value == null) return null;
  if (_permissions is EqualUnmodifiableMapView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// 실패했을 때 서버가 준 사유. 사용자에게 그대로 보여 준다.
@override final  String? errorMessage;

/// Create a copy of ChannelRolePolicyOperationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelRolePolicyOperationResponseCopyWith<_ChannelRolePolicyOperationResponse> get copyWith => __$ChannelRolePolicyOperationResponseCopyWithImpl<_ChannelRolePolicyOperationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChannelRolePolicyOperationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelRolePolicyOperationResponse&&(identical(other.operationId, operationId) || other.operationId == operationId)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._permissions, _permissions)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,operationId,status,const DeepCollectionEquality().hash(_permissions),errorMessage);

@override
String toString() {
  return 'ChannelRolePolicyOperationResponse(operationId: $operationId, status: $status, permissions: $permissions, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$ChannelRolePolicyOperationResponseCopyWith<$Res> implements $ChannelRolePolicyOperationResponseCopyWith<$Res> {
  factory _$ChannelRolePolicyOperationResponseCopyWith(_ChannelRolePolicyOperationResponse value, $Res Function(_ChannelRolePolicyOperationResponse) _then) = __$ChannelRolePolicyOperationResponseCopyWithImpl;
@override @useResult
$Res call({
 String operationId, String status, Map<String, bool>? permissions, String? errorMessage
});




}
/// @nodoc
class __$ChannelRolePolicyOperationResponseCopyWithImpl<$Res>
    implements _$ChannelRolePolicyOperationResponseCopyWith<$Res> {
  __$ChannelRolePolicyOperationResponseCopyWithImpl(this._self, this._then);

  final _ChannelRolePolicyOperationResponse _self;
  final $Res Function(_ChannelRolePolicyOperationResponse) _then;

/// Create a copy of ChannelRolePolicyOperationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? operationId = null,Object? status = null,Object? permissions = freezed,Object? errorMessage = freezed,}) {
  return _then(_ChannelRolePolicyOperationResponse(
operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,permissions: freezed == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
