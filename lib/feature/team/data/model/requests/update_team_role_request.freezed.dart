// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_team_role_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UpdateTeamRoleRequest {

 String? get name;/// `#RRGGBB`.
 String? get colorHex; Map<String, bool>? get permissions;
/// Create a copy of UpdateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateTeamRoleRequestCopyWith<UpdateTeamRoleRequest> get copyWith => _$UpdateTeamRoleRequestCopyWithImpl<UpdateTeamRoleRequest>(this as UpdateTeamRoleRequest, _$identity);

  /// Serializes this UpdateTeamRoleRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateTeamRoleRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&const DeepCollectionEquality().equals(other.permissions, permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,colorHex,const DeepCollectionEquality().hash(permissions));

@override
String toString() {
  return 'UpdateTeamRoleRequest(name: $name, colorHex: $colorHex, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class $UpdateTeamRoleRequestCopyWith<$Res>  {
  factory $UpdateTeamRoleRequestCopyWith(UpdateTeamRoleRequest value, $Res Function(UpdateTeamRoleRequest) _then) = _$UpdateTeamRoleRequestCopyWithImpl;
@useResult
$Res call({
 String? name, String? colorHex, Map<String, bool>? permissions
});




}
/// @nodoc
class _$UpdateTeamRoleRequestCopyWithImpl<$Res>
    implements $UpdateTeamRoleRequestCopyWith<$Res> {
  _$UpdateTeamRoleRequestCopyWithImpl(this._self, this._then);

  final UpdateTeamRoleRequest _self;
  final $Res Function(UpdateTeamRoleRequest) _then;

/// Create a copy of UpdateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? colorHex = freezed,Object? permissions = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,colorHex: freezed == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateTeamRoleRequest].
extension UpdateTeamRoleRequestPatterns on UpdateTeamRoleRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateTeamRoleRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateTeamRoleRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateTeamRoleRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateTeamRoleRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateTeamRoleRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateTeamRoleRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? colorHex,  Map<String, bool>? permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateTeamRoleRequest() when $default != null:
return $default(_that.name,_that.colorHex,_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? colorHex,  Map<String, bool>? permissions)  $default,) {final _that = this;
switch (_that) {
case _UpdateTeamRoleRequest():
return $default(_that.name,_that.colorHex,_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? colorHex,  Map<String, bool>? permissions)?  $default,) {final _that = this;
switch (_that) {
case _UpdateTeamRoleRequest() when $default != null:
return $default(_that.name,_that.colorHex,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, createFactory: false)
class _UpdateTeamRoleRequest implements UpdateTeamRoleRequest {
  const _UpdateTeamRoleRequest({this.name, this.colorHex, final  Map<String, bool>? permissions}): _permissions = permissions;
  

@override final  String? name;
/// `#RRGGBB`.
@override final  String? colorHex;
 final  Map<String, bool>? _permissions;
@override Map<String, bool>? get permissions {
  final value = _permissions;
  if (value == null) return null;
  if (_permissions is EqualUnmodifiableMapView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of UpdateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateTeamRoleRequestCopyWith<_UpdateTeamRoleRequest> get copyWith => __$UpdateTeamRoleRequestCopyWithImpl<_UpdateTeamRoleRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateTeamRoleRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateTeamRoleRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&const DeepCollectionEquality().equals(other._permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,colorHex,const DeepCollectionEquality().hash(_permissions));

@override
String toString() {
  return 'UpdateTeamRoleRequest(name: $name, colorHex: $colorHex, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$UpdateTeamRoleRequestCopyWith<$Res> implements $UpdateTeamRoleRequestCopyWith<$Res> {
  factory _$UpdateTeamRoleRequestCopyWith(_UpdateTeamRoleRequest value, $Res Function(_UpdateTeamRoleRequest) _then) = __$UpdateTeamRoleRequestCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? colorHex, Map<String, bool>? permissions
});




}
/// @nodoc
class __$UpdateTeamRoleRequestCopyWithImpl<$Res>
    implements _$UpdateTeamRoleRequestCopyWith<$Res> {
  __$UpdateTeamRoleRequestCopyWithImpl(this._self, this._then);

  final _UpdateTeamRoleRequest _self;
  final $Res Function(_UpdateTeamRoleRequest) _then;

/// Create a copy of UpdateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? colorHex = freezed,Object? permissions = freezed,}) {
  return _then(_UpdateTeamRoleRequest(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,colorHex: freezed == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>?,
  ));
}


}

// dart format on
