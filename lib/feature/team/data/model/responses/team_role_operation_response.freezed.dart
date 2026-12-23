// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'team_role_operation_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TeamRoleOperationResponse {

 String get operationId;/// `PENDING` / `PROCESSING` / `SUCCEEDED` / `FAILED`.
 String get status;/// 만들기·수정이 성공하면 바뀐 역할. 그 밖에는 null.
 TeamRoleResponse? get role;/// 실패했을 때 서버가 준 사유. 사용자에게 그대로 보여 준다.
 String? get errorMessage;
/// Create a copy of TeamRoleOperationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TeamRoleOperationResponseCopyWith<TeamRoleOperationResponse> get copyWith => _$TeamRoleOperationResponseCopyWithImpl<TeamRoleOperationResponse>(this as TeamRoleOperationResponse, _$identity);

  /// Serializes this TeamRoleOperationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamRoleOperationResponse&&(identical(other.operationId, operationId) || other.operationId == operationId)&&(identical(other.status, status) || other.status == status)&&(identical(other.role, role) || other.role == role)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,operationId,status,role,errorMessage);

@override
String toString() {
  return 'TeamRoleOperationResponse(operationId: $operationId, status: $status, role: $role, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $TeamRoleOperationResponseCopyWith<$Res>  {
  factory $TeamRoleOperationResponseCopyWith(TeamRoleOperationResponse value, $Res Function(TeamRoleOperationResponse) _then) = _$TeamRoleOperationResponseCopyWithImpl;
@useResult
$Res call({
 String operationId, String status, TeamRoleResponse? role, String? errorMessage
});


$TeamRoleResponseCopyWith<$Res>? get role;

}
/// @nodoc
class _$TeamRoleOperationResponseCopyWithImpl<$Res>
    implements $TeamRoleOperationResponseCopyWith<$Res> {
  _$TeamRoleOperationResponseCopyWithImpl(this._self, this._then);

  final TeamRoleOperationResponse _self;
  final $Res Function(TeamRoleOperationResponse) _then;

/// Create a copy of TeamRoleOperationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? operationId = null,Object? status = null,Object? role = freezed,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as TeamRoleResponse?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TeamRoleOperationResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TeamRoleResponseCopyWith<$Res>? get role {
    if (_self.role == null) {
    return null;
  }

  return $TeamRoleResponseCopyWith<$Res>(_self.role!, (value) {
    return _then(_self.copyWith(role: value));
  });
}
}


/// Adds pattern-matching-related methods to [TeamRoleOperationResponse].
extension TeamRoleOperationResponsePatterns on TeamRoleOperationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TeamRoleOperationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TeamRoleOperationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TeamRoleOperationResponse value)  $default,){
final _that = this;
switch (_that) {
case _TeamRoleOperationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TeamRoleOperationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TeamRoleOperationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String operationId,  String status,  TeamRoleResponse? role,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TeamRoleOperationResponse() when $default != null:
return $default(_that.operationId,_that.status,_that.role,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String operationId,  String status,  TeamRoleResponse? role,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _TeamRoleOperationResponse():
return $default(_that.operationId,_that.status,_that.role,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String operationId,  String status,  TeamRoleResponse? role,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _TeamRoleOperationResponse() when $default != null:
return $default(_that.operationId,_that.status,_that.role,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TeamRoleOperationResponse extends TeamRoleOperationResponse {
  const _TeamRoleOperationResponse({required this.operationId, this.status = 'PENDING', this.role, this.errorMessage}): super._();
  factory _TeamRoleOperationResponse.fromJson(Map<String, dynamic> json) => _$TeamRoleOperationResponseFromJson(json);

@override final  String operationId;
/// `PENDING` / `PROCESSING` / `SUCCEEDED` / `FAILED`.
@override@JsonKey() final  String status;
/// 만들기·수정이 성공하면 바뀐 역할. 그 밖에는 null.
@override final  TeamRoleResponse? role;
/// 실패했을 때 서버가 준 사유. 사용자에게 그대로 보여 준다.
@override final  String? errorMessage;

/// Create a copy of TeamRoleOperationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TeamRoleOperationResponseCopyWith<_TeamRoleOperationResponse> get copyWith => __$TeamRoleOperationResponseCopyWithImpl<_TeamRoleOperationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TeamRoleOperationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TeamRoleOperationResponse&&(identical(other.operationId, operationId) || other.operationId == operationId)&&(identical(other.status, status) || other.status == status)&&(identical(other.role, role) || other.role == role)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,operationId,status,role,errorMessage);

@override
String toString() {
  return 'TeamRoleOperationResponse(operationId: $operationId, status: $status, role: $role, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$TeamRoleOperationResponseCopyWith<$Res> implements $TeamRoleOperationResponseCopyWith<$Res> {
  factory _$TeamRoleOperationResponseCopyWith(_TeamRoleOperationResponse value, $Res Function(_TeamRoleOperationResponse) _then) = __$TeamRoleOperationResponseCopyWithImpl;
@override @useResult
$Res call({
 String operationId, String status, TeamRoleResponse? role, String? errorMessage
});


@override $TeamRoleResponseCopyWith<$Res>? get role;

}
/// @nodoc
class __$TeamRoleOperationResponseCopyWithImpl<$Res>
    implements _$TeamRoleOperationResponseCopyWith<$Res> {
  __$TeamRoleOperationResponseCopyWithImpl(this._self, this._then);

  final _TeamRoleOperationResponse _self;
  final $Res Function(_TeamRoleOperationResponse) _then;

/// Create a copy of TeamRoleOperationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? operationId = null,Object? status = null,Object? role = freezed,Object? errorMessage = freezed,}) {
  return _then(_TeamRoleOperationResponse(
operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as TeamRoleResponse?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TeamRoleOperationResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TeamRoleResponseCopyWith<$Res>? get role {
    if (_self.role == null) {
    return null;
  }

  return $TeamRoleResponseCopyWith<$Res>(_self.role!, (value) {
    return _then(_self.copyWith(role: value));
  });
}
}

// dart format on
