// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_team_role_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreateTeamRoleRequest {

 String get name;
/// Create a copy of CreateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateTeamRoleRequestCopyWith<CreateTeamRoleRequest> get copyWith => _$CreateTeamRoleRequestCopyWithImpl<CreateTeamRoleRequest>(this as CreateTeamRoleRequest, _$identity);

  /// Serializes this CreateTeamRoleRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateTeamRoleRequest&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name);

@override
String toString() {
  return 'CreateTeamRoleRequest(name: $name)';
}


}

/// @nodoc
abstract mixin class $CreateTeamRoleRequestCopyWith<$Res>  {
  factory $CreateTeamRoleRequestCopyWith(CreateTeamRoleRequest value, $Res Function(CreateTeamRoleRequest) _then) = _$CreateTeamRoleRequestCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$CreateTeamRoleRequestCopyWithImpl<$Res>
    implements $CreateTeamRoleRequestCopyWith<$Res> {
  _$CreateTeamRoleRequestCopyWithImpl(this._self, this._then);

  final CreateTeamRoleRequest _self;
  final $Res Function(CreateTeamRoleRequest) _then;

/// Create a copy of CreateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateTeamRoleRequest].
extension CreateTeamRoleRequestPatterns on CreateTeamRoleRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateTeamRoleRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateTeamRoleRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateTeamRoleRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateTeamRoleRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateTeamRoleRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateTeamRoleRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateTeamRoleRequest() when $default != null:
return $default(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name)  $default,) {final _that = this;
switch (_that) {
case _CreateTeamRoleRequest():
return $default(_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name)?  $default,) {final _that = this;
switch (_that) {
case _CreateTeamRoleRequest() when $default != null:
return $default(_that.name);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, createFactory: false)
class _CreateTeamRoleRequest implements CreateTeamRoleRequest {
  const _CreateTeamRoleRequest({required this.name});
  

@override final  String name;

/// Create a copy of CreateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateTeamRoleRequestCopyWith<_CreateTeamRoleRequest> get copyWith => __$CreateTeamRoleRequestCopyWithImpl<_CreateTeamRoleRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateTeamRoleRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateTeamRoleRequest&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name);

@override
String toString() {
  return 'CreateTeamRoleRequest(name: $name)';
}


}

/// @nodoc
abstract mixin class _$CreateTeamRoleRequestCopyWith<$Res> implements $CreateTeamRoleRequestCopyWith<$Res> {
  factory _$CreateTeamRoleRequestCopyWith(_CreateTeamRoleRequest value, $Res Function(_CreateTeamRoleRequest) _then) = __$CreateTeamRoleRequestCopyWithImpl;
@override @useResult
$Res call({
 String name
});




}
/// @nodoc
class __$CreateTeamRoleRequestCopyWithImpl<$Res>
    implements _$CreateTeamRoleRequestCopyWith<$Res> {
  __$CreateTeamRoleRequestCopyWithImpl(this._self, this._then);

  final _CreateTeamRoleRequest _self;
  final $Res Function(_CreateTeamRoleRequest) _then;

/// Create a copy of CreateTeamRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(_CreateTeamRoleRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
