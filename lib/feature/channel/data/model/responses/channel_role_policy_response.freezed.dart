// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_role_policy_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelRolePolicyResponse {

 int get roleId;/// 이 채널에서 덮어쓴 권한. true 는 허용, false 는 거부. 없는 키는 역할 기본값을 따른다.
 Map<String, bool> get permissions;
/// Create a copy of ChannelRolePolicyResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelRolePolicyResponseCopyWith<ChannelRolePolicyResponse> get copyWith => _$ChannelRolePolicyResponseCopyWithImpl<ChannelRolePolicyResponse>(this as ChannelRolePolicyResponse, _$identity);

  /// Serializes this ChannelRolePolicyResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelRolePolicyResponse&&(identical(other.roleId, roleId) || other.roleId == roleId)&&const DeepCollectionEquality().equals(other.permissions, permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roleId,const DeepCollectionEquality().hash(permissions));

@override
String toString() {
  return 'ChannelRolePolicyResponse(roleId: $roleId, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class $ChannelRolePolicyResponseCopyWith<$Res>  {
  factory $ChannelRolePolicyResponseCopyWith(ChannelRolePolicyResponse value, $Res Function(ChannelRolePolicyResponse) _then) = _$ChannelRolePolicyResponseCopyWithImpl;
@useResult
$Res call({
 int roleId, Map<String, bool> permissions
});




}
/// @nodoc
class _$ChannelRolePolicyResponseCopyWithImpl<$Res>
    implements $ChannelRolePolicyResponseCopyWith<$Res> {
  _$ChannelRolePolicyResponseCopyWithImpl(this._self, this._then);

  final ChannelRolePolicyResponse _self;
  final $Res Function(ChannelRolePolicyResponse) _then;

/// Create a copy of ChannelRolePolicyResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roleId = null,Object? permissions = null,}) {
  return _then(_self.copyWith(
roleId: null == roleId ? _self.roleId : roleId // ignore: cast_nullable_to_non_nullable
as int,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChannelRolePolicyResponse].
extension ChannelRolePolicyResponsePatterns on ChannelRolePolicyResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChannelRolePolicyResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChannelRolePolicyResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChannelRolePolicyResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChannelRolePolicyResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChannelRolePolicyResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChannelRolePolicyResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roleId,  Map<String, bool> permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChannelRolePolicyResponse() when $default != null:
return $default(_that.roleId,_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roleId,  Map<String, bool> permissions)  $default,) {final _that = this;
switch (_that) {
case _ChannelRolePolicyResponse():
return $default(_that.roleId,_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roleId,  Map<String, bool> permissions)?  $default,) {final _that = this;
switch (_that) {
case _ChannelRolePolicyResponse() when $default != null:
return $default(_that.roleId,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChannelRolePolicyResponse implements ChannelRolePolicyResponse {
  const _ChannelRolePolicyResponse({required this.roleId, final  Map<String, bool> permissions = const {}}): _permissions = permissions;
  factory _ChannelRolePolicyResponse.fromJson(Map<String, dynamic> json) => _$ChannelRolePolicyResponseFromJson(json);

@override final  int roleId;
/// 이 채널에서 덮어쓴 권한. true 는 허용, false 는 거부. 없는 키는 역할 기본값을 따른다.
 final  Map<String, bool> _permissions;
/// 이 채널에서 덮어쓴 권한. true 는 허용, false 는 거부. 없는 키는 역할 기본값을 따른다.
@override@JsonKey() Map<String, bool> get permissions {
  if (_permissions is EqualUnmodifiableMapView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_permissions);
}


/// Create a copy of ChannelRolePolicyResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelRolePolicyResponseCopyWith<_ChannelRolePolicyResponse> get copyWith => __$ChannelRolePolicyResponseCopyWithImpl<_ChannelRolePolicyResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChannelRolePolicyResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelRolePolicyResponse&&(identical(other.roleId, roleId) || other.roleId == roleId)&&const DeepCollectionEquality().equals(other._permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roleId,const DeepCollectionEquality().hash(_permissions));

@override
String toString() {
  return 'ChannelRolePolicyResponse(roleId: $roleId, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$ChannelRolePolicyResponseCopyWith<$Res> implements $ChannelRolePolicyResponseCopyWith<$Res> {
  factory _$ChannelRolePolicyResponseCopyWith(_ChannelRolePolicyResponse value, $Res Function(_ChannelRolePolicyResponse) _then) = __$ChannelRolePolicyResponseCopyWithImpl;
@override @useResult
$Res call({
 int roleId, Map<String, bool> permissions
});




}
/// @nodoc
class __$ChannelRolePolicyResponseCopyWithImpl<$Res>
    implements _$ChannelRolePolicyResponseCopyWith<$Res> {
  __$ChannelRolePolicyResponseCopyWithImpl(this._self, this._then);

  final _ChannelRolePolicyResponse _self;
  final $Res Function(_ChannelRolePolicyResponse) _then;

/// Create a copy of ChannelRolePolicyResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roleId = null,Object? permissions = null,}) {
  return _then(_ChannelRolePolicyResponse(
roleId: null == roleId ? _self.roleId : roleId // ignore: cast_nullable_to_non_nullable
as int,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

// dart format on
