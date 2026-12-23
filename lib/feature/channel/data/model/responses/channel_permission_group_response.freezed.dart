// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_permission_group_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelPermissionGroupResponse {

 String get title; List<ChannelPermissionResponse> get permissions;
/// Create a copy of ChannelPermissionGroupResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelPermissionGroupResponseCopyWith<ChannelPermissionGroupResponse> get copyWith => _$ChannelPermissionGroupResponseCopyWithImpl<ChannelPermissionGroupResponse>(this as ChannelPermissionGroupResponse, _$identity);

  /// Serializes this ChannelPermissionGroupResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelPermissionGroupResponse&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.permissions, permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,const DeepCollectionEquality().hash(permissions));

@override
String toString() {
  return 'ChannelPermissionGroupResponse(title: $title, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class $ChannelPermissionGroupResponseCopyWith<$Res>  {
  factory $ChannelPermissionGroupResponseCopyWith(ChannelPermissionGroupResponse value, $Res Function(ChannelPermissionGroupResponse) _then) = _$ChannelPermissionGroupResponseCopyWithImpl;
@useResult
$Res call({
 String title, List<ChannelPermissionResponse> permissions
});




}
/// @nodoc
class _$ChannelPermissionGroupResponseCopyWithImpl<$Res>
    implements $ChannelPermissionGroupResponseCopyWith<$Res> {
  _$ChannelPermissionGroupResponseCopyWithImpl(this._self, this._then);

  final ChannelPermissionGroupResponse _self;
  final $Res Function(ChannelPermissionGroupResponse) _then;

/// Create a copy of ChannelPermissionGroupResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? permissions = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<ChannelPermissionResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChannelPermissionGroupResponse].
extension ChannelPermissionGroupResponsePatterns on ChannelPermissionGroupResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChannelPermissionGroupResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChannelPermissionGroupResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChannelPermissionGroupResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChannelPermissionGroupResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChannelPermissionGroupResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChannelPermissionGroupResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  List<ChannelPermissionResponse> permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChannelPermissionGroupResponse() when $default != null:
return $default(_that.title,_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  List<ChannelPermissionResponse> permissions)  $default,) {final _that = this;
switch (_that) {
case _ChannelPermissionGroupResponse():
return $default(_that.title,_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  List<ChannelPermissionResponse> permissions)?  $default,) {final _that = this;
switch (_that) {
case _ChannelPermissionGroupResponse() when $default != null:
return $default(_that.title,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChannelPermissionGroupResponse implements ChannelPermissionGroupResponse {
  const _ChannelPermissionGroupResponse({this.title = '', final  List<ChannelPermissionResponse> permissions = const []}): _permissions = permissions;
  factory _ChannelPermissionGroupResponse.fromJson(Map<String, dynamic> json) => _$ChannelPermissionGroupResponseFromJson(json);

@override@JsonKey() final  String title;
 final  List<ChannelPermissionResponse> _permissions;
@override@JsonKey() List<ChannelPermissionResponse> get permissions {
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permissions);
}


/// Create a copy of ChannelPermissionGroupResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelPermissionGroupResponseCopyWith<_ChannelPermissionGroupResponse> get copyWith => __$ChannelPermissionGroupResponseCopyWithImpl<_ChannelPermissionGroupResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChannelPermissionGroupResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelPermissionGroupResponse&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other._permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,const DeepCollectionEquality().hash(_permissions));

@override
String toString() {
  return 'ChannelPermissionGroupResponse(title: $title, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$ChannelPermissionGroupResponseCopyWith<$Res> implements $ChannelPermissionGroupResponseCopyWith<$Res> {
  factory _$ChannelPermissionGroupResponseCopyWith(_ChannelPermissionGroupResponse value, $Res Function(_ChannelPermissionGroupResponse) _then) = __$ChannelPermissionGroupResponseCopyWithImpl;
@override @useResult
$Res call({
 String title, List<ChannelPermissionResponse> permissions
});




}
/// @nodoc
class __$ChannelPermissionGroupResponseCopyWithImpl<$Res>
    implements _$ChannelPermissionGroupResponseCopyWith<$Res> {
  __$ChannelPermissionGroupResponseCopyWithImpl(this._self, this._then);

  final _ChannelPermissionGroupResponse _self;
  final $Res Function(_ChannelPermissionGroupResponse) _then;

/// Create a copy of ChannelPermissionGroupResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? permissions = null,}) {
  return _then(_ChannelPermissionGroupResponse(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<ChannelPermissionResponse>,
  ));
}


}

// dart format on
