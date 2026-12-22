// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_webhook_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreateWebhookRequest {

 String get name;/// 켜면 실행 요청에 `X-Webhook-Secret` 헤더로 비밀키를 실어야 한다.
 bool get isSecure;
/// Create a copy of CreateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateWebhookRequestCopyWith<CreateWebhookRequest> get copyWith => _$CreateWebhookRequestCopyWithImpl<CreateWebhookRequest>(this as CreateWebhookRequest, _$identity);

  /// Serializes this CreateWebhookRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateWebhookRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.isSecure, isSecure) || other.isSecure == isSecure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,isSecure);

@override
String toString() {
  return 'CreateWebhookRequest(name: $name, isSecure: $isSecure)';
}


}

/// @nodoc
abstract mixin class $CreateWebhookRequestCopyWith<$Res>  {
  factory $CreateWebhookRequestCopyWith(CreateWebhookRequest value, $Res Function(CreateWebhookRequest) _then) = _$CreateWebhookRequestCopyWithImpl;
@useResult
$Res call({
 String name, bool isSecure
});




}
/// @nodoc
class _$CreateWebhookRequestCopyWithImpl<$Res>
    implements $CreateWebhookRequestCopyWith<$Res> {
  _$CreateWebhookRequestCopyWithImpl(this._self, this._then);

  final CreateWebhookRequest _self;
  final $Res Function(CreateWebhookRequest) _then;

/// Create a copy of CreateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? isSecure = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isSecure: null == isSecure ? _self.isSecure : isSecure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateWebhookRequest].
extension CreateWebhookRequestPatterns on CreateWebhookRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateWebhookRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateWebhookRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateWebhookRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateWebhookRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateWebhookRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateWebhookRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  bool isSecure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateWebhookRequest() when $default != null:
return $default(_that.name,_that.isSecure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  bool isSecure)  $default,) {final _that = this;
switch (_that) {
case _CreateWebhookRequest():
return $default(_that.name,_that.isSecure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  bool isSecure)?  $default,) {final _that = this;
switch (_that) {
case _CreateWebhookRequest() when $default != null:
return $default(_that.name,_that.isSecure);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _CreateWebhookRequest implements CreateWebhookRequest {
  const _CreateWebhookRequest({required this.name, required this.isSecure});
  

@override final  String name;
/// 켜면 실행 요청에 `X-Webhook-Secret` 헤더로 비밀키를 실어야 한다.
@override final  bool isSecure;

/// Create a copy of CreateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateWebhookRequestCopyWith<_CreateWebhookRequest> get copyWith => __$CreateWebhookRequestCopyWithImpl<_CreateWebhookRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateWebhookRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateWebhookRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.isSecure, isSecure) || other.isSecure == isSecure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,isSecure);

@override
String toString() {
  return 'CreateWebhookRequest(name: $name, isSecure: $isSecure)';
}


}

/// @nodoc
abstract mixin class _$CreateWebhookRequestCopyWith<$Res> implements $CreateWebhookRequestCopyWith<$Res> {
  factory _$CreateWebhookRequestCopyWith(_CreateWebhookRequest value, $Res Function(_CreateWebhookRequest) _then) = __$CreateWebhookRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, bool isSecure
});




}
/// @nodoc
class __$CreateWebhookRequestCopyWithImpl<$Res>
    implements _$CreateWebhookRequestCopyWith<$Res> {
  __$CreateWebhookRequestCopyWithImpl(this._self, this._then);

  final _CreateWebhookRequest _self;
  final $Res Function(_CreateWebhookRequest) _then;

/// Create a copy of CreateWebhookRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? isSecure = null,}) {
  return _then(_CreateWebhookRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isSecure: null == isSecure ? _self.isSecure : isSecure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
