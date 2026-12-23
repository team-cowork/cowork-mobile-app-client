// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'webhook_security_mode_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WebhookSecurityModeRequest {

 bool get isSecure;
/// Create a copy of WebhookSecurityModeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WebhookSecurityModeRequestCopyWith<WebhookSecurityModeRequest> get copyWith => _$WebhookSecurityModeRequestCopyWithImpl<WebhookSecurityModeRequest>(this as WebhookSecurityModeRequest, _$identity);

  /// Serializes this WebhookSecurityModeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WebhookSecurityModeRequest&&(identical(other.isSecure, isSecure) || other.isSecure == isSecure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,isSecure);

@override
String toString() {
  return 'WebhookSecurityModeRequest(isSecure: $isSecure)';
}


}

/// @nodoc
abstract mixin class $WebhookSecurityModeRequestCopyWith<$Res>  {
  factory $WebhookSecurityModeRequestCopyWith(WebhookSecurityModeRequest value, $Res Function(WebhookSecurityModeRequest) _then) = _$WebhookSecurityModeRequestCopyWithImpl;
@useResult
$Res call({
 bool isSecure
});




}
/// @nodoc
class _$WebhookSecurityModeRequestCopyWithImpl<$Res>
    implements $WebhookSecurityModeRequestCopyWith<$Res> {
  _$WebhookSecurityModeRequestCopyWithImpl(this._self, this._then);

  final WebhookSecurityModeRequest _self;
  final $Res Function(WebhookSecurityModeRequest) _then;

/// Create a copy of WebhookSecurityModeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isSecure = null,}) {
  return _then(_self.copyWith(
isSecure: null == isSecure ? _self.isSecure : isSecure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WebhookSecurityModeRequest].
extension WebhookSecurityModeRequestPatterns on WebhookSecurityModeRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WebhookSecurityModeRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WebhookSecurityModeRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WebhookSecurityModeRequest value)  $default,){
final _that = this;
switch (_that) {
case _WebhookSecurityModeRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WebhookSecurityModeRequest value)?  $default,){
final _that = this;
switch (_that) {
case _WebhookSecurityModeRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isSecure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WebhookSecurityModeRequest() when $default != null:
return $default(_that.isSecure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isSecure)  $default,) {final _that = this;
switch (_that) {
case _WebhookSecurityModeRequest():
return $default(_that.isSecure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isSecure)?  $default,) {final _that = this;
switch (_that) {
case _WebhookSecurityModeRequest() when $default != null:
return $default(_that.isSecure);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _WebhookSecurityModeRequest implements WebhookSecurityModeRequest {
  const _WebhookSecurityModeRequest({required this.isSecure});
  

@override final  bool isSecure;

/// Create a copy of WebhookSecurityModeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WebhookSecurityModeRequestCopyWith<_WebhookSecurityModeRequest> get copyWith => __$WebhookSecurityModeRequestCopyWithImpl<_WebhookSecurityModeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WebhookSecurityModeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WebhookSecurityModeRequest&&(identical(other.isSecure, isSecure) || other.isSecure == isSecure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,isSecure);

@override
String toString() {
  return 'WebhookSecurityModeRequest(isSecure: $isSecure)';
}


}

/// @nodoc
abstract mixin class _$WebhookSecurityModeRequestCopyWith<$Res> implements $WebhookSecurityModeRequestCopyWith<$Res> {
  factory _$WebhookSecurityModeRequestCopyWith(_WebhookSecurityModeRequest value, $Res Function(_WebhookSecurityModeRequest) _then) = __$WebhookSecurityModeRequestCopyWithImpl;
@override @useResult
$Res call({
 bool isSecure
});




}
/// @nodoc
class __$WebhookSecurityModeRequestCopyWithImpl<$Res>
    implements _$WebhookSecurityModeRequestCopyWith<$Res> {
  __$WebhookSecurityModeRequestCopyWithImpl(this._self, this._then);

  final _WebhookSecurityModeRequest _self;
  final $Res Function(_WebhookSecurityModeRequest) _then;

/// Create a copy of WebhookSecurityModeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isSecure = null,}) {
  return _then(_WebhookSecurityModeRequest(
isSecure: null == isSecure ? _self.isSecure : isSecure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
