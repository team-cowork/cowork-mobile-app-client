// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upsert_channel_role_policy_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UpsertChannelRolePolicyRequest {

/// 권한 키(`message_send` 등)별 허용(true)·거부(false). 하나 이상이어야 한다.
 Map<String, bool> get permissions;
/// Create a copy of UpsertChannelRolePolicyRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpsertChannelRolePolicyRequestCopyWith<UpsertChannelRolePolicyRequest> get copyWith => _$UpsertChannelRolePolicyRequestCopyWithImpl<UpsertChannelRolePolicyRequest>(this as UpsertChannelRolePolicyRequest, _$identity);

  /// Serializes this UpsertChannelRolePolicyRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpsertChannelRolePolicyRequest&&const DeepCollectionEquality().equals(other.permissions, permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(permissions));

@override
String toString() {
  return 'UpsertChannelRolePolicyRequest(permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class $UpsertChannelRolePolicyRequestCopyWith<$Res>  {
  factory $UpsertChannelRolePolicyRequestCopyWith(UpsertChannelRolePolicyRequest value, $Res Function(UpsertChannelRolePolicyRequest) _then) = _$UpsertChannelRolePolicyRequestCopyWithImpl;
@useResult
$Res call({
 Map<String, bool> permissions
});




}
/// @nodoc
class _$UpsertChannelRolePolicyRequestCopyWithImpl<$Res>
    implements $UpsertChannelRolePolicyRequestCopyWith<$Res> {
  _$UpsertChannelRolePolicyRequestCopyWithImpl(this._self, this._then);

  final UpsertChannelRolePolicyRequest _self;
  final $Res Function(UpsertChannelRolePolicyRequest) _then;

/// Create a copy of UpsertChannelRolePolicyRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? permissions = null,}) {
  return _then(_self.copyWith(
permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpsertChannelRolePolicyRequest].
extension UpsertChannelRolePolicyRequestPatterns on UpsertChannelRolePolicyRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpsertChannelRolePolicyRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpsertChannelRolePolicyRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpsertChannelRolePolicyRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpsertChannelRolePolicyRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpsertChannelRolePolicyRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpsertChannelRolePolicyRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, bool> permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpsertChannelRolePolicyRequest() when $default != null:
return $default(_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, bool> permissions)  $default,) {final _that = this;
switch (_that) {
case _UpsertChannelRolePolicyRequest():
return $default(_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, bool> permissions)?  $default,) {final _that = this;
switch (_that) {
case _UpsertChannelRolePolicyRequest() when $default != null:
return $default(_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _UpsertChannelRolePolicyRequest implements UpsertChannelRolePolicyRequest {
  const _UpsertChannelRolePolicyRequest({required final  Map<String, bool> permissions}): _permissions = permissions;
  

/// 권한 키(`message_send` 등)별 허용(true)·거부(false). 하나 이상이어야 한다.
 final  Map<String, bool> _permissions;
/// 권한 키(`message_send` 등)별 허용(true)·거부(false). 하나 이상이어야 한다.
@override Map<String, bool> get permissions {
  if (_permissions is EqualUnmodifiableMapView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_permissions);
}


/// Create a copy of UpsertChannelRolePolicyRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpsertChannelRolePolicyRequestCopyWith<_UpsertChannelRolePolicyRequest> get copyWith => __$UpsertChannelRolePolicyRequestCopyWithImpl<_UpsertChannelRolePolicyRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpsertChannelRolePolicyRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpsertChannelRolePolicyRequest&&const DeepCollectionEquality().equals(other._permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_permissions));

@override
String toString() {
  return 'UpsertChannelRolePolicyRequest(permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$UpsertChannelRolePolicyRequestCopyWith<$Res> implements $UpsertChannelRolePolicyRequestCopyWith<$Res> {
  factory _$UpsertChannelRolePolicyRequestCopyWith(_UpsertChannelRolePolicyRequest value, $Res Function(_UpsertChannelRolePolicyRequest) _then) = __$UpsertChannelRolePolicyRequestCopyWithImpl;
@override @useResult
$Res call({
 Map<String, bool> permissions
});




}
/// @nodoc
class __$UpsertChannelRolePolicyRequestCopyWithImpl<$Res>
    implements _$UpsertChannelRolePolicyRequestCopyWith<$Res> {
  __$UpsertChannelRolePolicyRequestCopyWithImpl(this._self, this._then);

  final _UpsertChannelRolePolicyRequest _self;
  final $Res Function(_UpsertChannelRolePolicyRequest) _then;

/// Create a copy of UpsertChannelRolePolicyRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? permissions = null,}) {
  return _then(_UpsertChannelRolePolicyRequest(
permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

// dart format on
