// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_webhook_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UpdateWebhookRequest {

 String? get name; bool? get isActive;
/// Create a copy of UpdateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateWebhookRequestCopyWith<UpdateWebhookRequest> get copyWith => _$UpdateWebhookRequestCopyWithImpl<UpdateWebhookRequest>(this as UpdateWebhookRequest, _$identity);

  /// Serializes this UpdateWebhookRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateWebhookRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,isActive);

@override
String toString() {
  return 'UpdateWebhookRequest(name: $name, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $UpdateWebhookRequestCopyWith<$Res>  {
  factory $UpdateWebhookRequestCopyWith(UpdateWebhookRequest value, $Res Function(UpdateWebhookRequest) _then) = _$UpdateWebhookRequestCopyWithImpl;
@useResult
$Res call({
 String? name, bool? isActive
});




}
/// @nodoc
class _$UpdateWebhookRequestCopyWithImpl<$Res>
    implements $UpdateWebhookRequestCopyWith<$Res> {
  _$UpdateWebhookRequestCopyWithImpl(this._self, this._then);

  final UpdateWebhookRequest _self;
  final $Res Function(UpdateWebhookRequest) _then;

/// Create a copy of UpdateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? isActive = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateWebhookRequest].
extension UpdateWebhookRequestPatterns on UpdateWebhookRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateWebhookRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateWebhookRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateWebhookRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateWebhookRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateWebhookRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateWebhookRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  bool? isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateWebhookRequest() when $default != null:
return $default(_that.name,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  bool? isActive)  $default,) {final _that = this;
switch (_that) {
case _UpdateWebhookRequest():
return $default(_that.name,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  bool? isActive)?  $default,) {final _that = this;
switch (_that) {
case _UpdateWebhookRequest() when $default != null:
return $default(_that.name,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _UpdateWebhookRequest implements UpdateWebhookRequest {
  const _UpdateWebhookRequest({this.name, this.isActive});
  

@override final  String? name;
@override final  bool? isActive;

/// Create a copy of UpdateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateWebhookRequestCopyWith<_UpdateWebhookRequest> get copyWith => __$UpdateWebhookRequestCopyWithImpl<_UpdateWebhookRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateWebhookRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateWebhookRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,isActive);

@override
String toString() {
  return 'UpdateWebhookRequest(name: $name, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$UpdateWebhookRequestCopyWith<$Res> implements $UpdateWebhookRequestCopyWith<$Res> {
  factory _$UpdateWebhookRequestCopyWith(_UpdateWebhookRequest value, $Res Function(_UpdateWebhookRequest) _then) = __$UpdateWebhookRequestCopyWithImpl;
@override @useResult
$Res call({
 String? name, bool? isActive
});




}
/// @nodoc
class __$UpdateWebhookRequestCopyWithImpl<$Res>
    implements _$UpdateWebhookRequestCopyWith<$Res> {
  __$UpdateWebhookRequestCopyWithImpl(this._self, this._then);

  final _UpdateWebhookRequest _self;
  final $Res Function(_UpdateWebhookRequest) _then;

/// Create a copy of UpdateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? isActive = freezed,}) {
  return _then(_UpdateWebhookRequest(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
