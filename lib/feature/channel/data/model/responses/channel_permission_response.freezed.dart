// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_permission_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelPermissionResponse {

/// 정책 `permissions` 의 키(`message_send` 등).
 String get key; String get title; String get description;
/// Create a copy of ChannelPermissionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelPermissionResponseCopyWith<ChannelPermissionResponse> get copyWith => _$ChannelPermissionResponseCopyWithImpl<ChannelPermissionResponse>(this as ChannelPermissionResponse, _$identity);

  /// Serializes this ChannelPermissionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelPermissionResponse&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,title,description);

@override
String toString() {
  return 'ChannelPermissionResponse(key: $key, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class $ChannelPermissionResponseCopyWith<$Res>  {
  factory $ChannelPermissionResponseCopyWith(ChannelPermissionResponse value, $Res Function(ChannelPermissionResponse) _then) = _$ChannelPermissionResponseCopyWithImpl;
@useResult
$Res call({
 String key, String title, String description
});




}
/// @nodoc
class _$ChannelPermissionResponseCopyWithImpl<$Res>
    implements $ChannelPermissionResponseCopyWith<$Res> {
  _$ChannelPermissionResponseCopyWithImpl(this._self, this._then);

  final ChannelPermissionResponse _self;
  final $Res Function(ChannelPermissionResponse) _then;

/// Create a copy of ChannelPermissionResponse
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


/// Adds pattern-matching-related methods to [ChannelPermissionResponse].
extension ChannelPermissionResponsePatterns on ChannelPermissionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChannelPermissionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChannelPermissionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChannelPermissionResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChannelPermissionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChannelPermissionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChannelPermissionResponse() when $default != null:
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
case _ChannelPermissionResponse() when $default != null:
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
case _ChannelPermissionResponse():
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
case _ChannelPermissionResponse() when $default != null:
return $default(_that.key,_that.title,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChannelPermissionResponse implements ChannelPermissionResponse {
  const _ChannelPermissionResponse({required this.key, this.title = '', this.description = ''});
  factory _ChannelPermissionResponse.fromJson(Map<String, dynamic> json) => _$ChannelPermissionResponseFromJson(json);

/// 정책 `permissions` 의 키(`message_send` 등).
@override final  String key;
@override@JsonKey() final  String title;
@override@JsonKey() final  String description;

/// Create a copy of ChannelPermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelPermissionResponseCopyWith<_ChannelPermissionResponse> get copyWith => __$ChannelPermissionResponseCopyWithImpl<_ChannelPermissionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChannelPermissionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelPermissionResponse&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,title,description);

@override
String toString() {
  return 'ChannelPermissionResponse(key: $key, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class _$ChannelPermissionResponseCopyWith<$Res> implements $ChannelPermissionResponseCopyWith<$Res> {
  factory _$ChannelPermissionResponseCopyWith(_ChannelPermissionResponse value, $Res Function(_ChannelPermissionResponse) _then) = __$ChannelPermissionResponseCopyWithImpl;
@override @useResult
$Res call({
 String key, String title, String description
});




}
/// @nodoc
class __$ChannelPermissionResponseCopyWithImpl<$Res>
    implements _$ChannelPermissionResponseCopyWith<$Res> {
  __$ChannelPermissionResponseCopyWithImpl(this._self, this._then);

  final _ChannelPermissionResponse _self;
  final $Res Function(_ChannelPermissionResponse) _then;

/// Create a copy of ChannelPermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? title = null,Object? description = null,}) {
  return _then(_ChannelPermissionResponse(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
