// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'role_permission_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RolePermissionResponse {

/// 역할의 `permissions` 키(`manage_team` 등).
 String get key; String get title; String get description;
/// Create a copy of RolePermissionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RolePermissionResponseCopyWith<RolePermissionResponse> get copyWith => _$RolePermissionResponseCopyWithImpl<RolePermissionResponse>(this as RolePermissionResponse, _$identity);

  /// Serializes this RolePermissionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RolePermissionResponse&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,title,description);

@override
String toString() {
  return 'RolePermissionResponse(key: $key, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class $RolePermissionResponseCopyWith<$Res>  {
  factory $RolePermissionResponseCopyWith(RolePermissionResponse value, $Res Function(RolePermissionResponse) _then) = _$RolePermissionResponseCopyWithImpl;
@useResult
$Res call({
 String key, String title, String description
});




}
/// @nodoc
class _$RolePermissionResponseCopyWithImpl<$Res>
    implements $RolePermissionResponseCopyWith<$Res> {
  _$RolePermissionResponseCopyWithImpl(this._self, this._then);

  final RolePermissionResponse _self;
  final $Res Function(RolePermissionResponse) _then;

/// Create a copy of RolePermissionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? title = null,Object? description = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RolePermissionResponse].
extension RolePermissionResponsePatterns on RolePermissionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RolePermissionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RolePermissionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RolePermissionResponse value)  $default,){
final _that = this;
switch (_that) {
case _RolePermissionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RolePermissionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RolePermissionResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String title,  String description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RolePermissionResponse() when $default != null:
return $default(_that.key,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String title,  String description)  $default,) {final _that = this;
switch (_that) {
case _RolePermissionResponse():
return $default(_that.key,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String title,  String description)?  $default,) {final _that = this;
switch (_that) {
case _RolePermissionResponse() when $default != null:
return $default(_that.key,_that.title,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RolePermissionResponse implements RolePermissionResponse {
  const _RolePermissionResponse({required this.key, this.title = '', this.description = ''});
  factory _RolePermissionResponse.fromJson(Map<String, dynamic> json) => _$RolePermissionResponseFromJson(json);

/// 역할의 `permissions` 키(`manage_team` 등).
@override final  String key;
@override@JsonKey() final  String title;
@override@JsonKey() final  String description;

/// Create a copy of RolePermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RolePermissionResponseCopyWith<_RolePermissionResponse> get copyWith => __$RolePermissionResponseCopyWithImpl<_RolePermissionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RolePermissionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RolePermissionResponse&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,title,description);

@override
String toString() {
  return 'RolePermissionResponse(key: $key, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class _$RolePermissionResponseCopyWith<$Res> implements $RolePermissionResponseCopyWith<$Res> {
  factory _$RolePermissionResponseCopyWith(_RolePermissionResponse value, $Res Function(_RolePermissionResponse) _then) = __$RolePermissionResponseCopyWithImpl;
@override @useResult
$Res call({
 String key, String title, String description
});




}
/// @nodoc
class __$RolePermissionResponseCopyWithImpl<$Res>
    implements _$RolePermissionResponseCopyWith<$Res> {
  __$RolePermissionResponseCopyWithImpl(this._self, this._then);

  final _RolePermissionResponse _self;
  final $Res Function(_RolePermissionResponse) _then;

/// Create a copy of RolePermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? title = null,Object? description = null,}) {
  return _then(_RolePermissionResponse(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
