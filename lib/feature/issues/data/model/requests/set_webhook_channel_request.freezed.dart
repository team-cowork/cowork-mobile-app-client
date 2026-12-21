// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_webhook_channel_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SetWebhookChannelRequest {

 int get channelId;
/// Create a copy of SetWebhookChannelRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetWebhookChannelRequestCopyWith<SetWebhookChannelRequest> get copyWith => _$SetWebhookChannelRequestCopyWithImpl<SetWebhookChannelRequest>(this as SetWebhookChannelRequest, _$identity);

  /// Serializes this SetWebhookChannelRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetWebhookChannelRequest&&(identical(other.channelId, channelId) || other.channelId == channelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,channelId);

@override
String toString() {
  return 'SetWebhookChannelRequest(channelId: $channelId)';
}


}

/// @nodoc
abstract mixin class $SetWebhookChannelRequestCopyWith<$Res>  {
  factory $SetWebhookChannelRequestCopyWith(SetWebhookChannelRequest value, $Res Function(SetWebhookChannelRequest) _then) = _$SetWebhookChannelRequestCopyWithImpl;
@useResult
$Res call({
 int channelId
});




}
/// @nodoc
class _$SetWebhookChannelRequestCopyWithImpl<$Res>
    implements $SetWebhookChannelRequestCopyWith<$Res> {
  _$SetWebhookChannelRequestCopyWithImpl(this._self, this._then);

  final SetWebhookChannelRequest _self;
  final $Res Function(SetWebhookChannelRequest) _then;

/// Create a copy of SetWebhookChannelRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? channelId = null,}) {
  return _then(_self.copyWith(
channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SetWebhookChannelRequest].
extension SetWebhookChannelRequestPatterns on SetWebhookChannelRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetWebhookChannelRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetWebhookChannelRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetWebhookChannelRequest value)  $default,){
final _that = this;
switch (_that) {
case _SetWebhookChannelRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetWebhookChannelRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SetWebhookChannelRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int channelId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetWebhookChannelRequest() when $default != null:
return $default(_that.channelId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int channelId)  $default,) {final _that = this;
switch (_that) {
case _SetWebhookChannelRequest():
return $default(_that.channelId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int channelId)?  $default,) {final _that = this;
switch (_that) {
case _SetWebhookChannelRequest() when $default != null:
return $default(_that.channelId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _SetWebhookChannelRequest implements SetWebhookChannelRequest {
  const _SetWebhookChannelRequest({required this.channelId});
  

@override final  int channelId;

/// Create a copy of SetWebhookChannelRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetWebhookChannelRequestCopyWith<_SetWebhookChannelRequest> get copyWith => __$SetWebhookChannelRequestCopyWithImpl<_SetWebhookChannelRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetWebhookChannelRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetWebhookChannelRequest&&(identical(other.channelId, channelId) || other.channelId == channelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,channelId);

@override
String toString() {
  return 'SetWebhookChannelRequest(channelId: $channelId)';
}


}

/// @nodoc
abstract mixin class _$SetWebhookChannelRequestCopyWith<$Res> implements $SetWebhookChannelRequestCopyWith<$Res> {
  factory _$SetWebhookChannelRequestCopyWith(_SetWebhookChannelRequest value, $Res Function(_SetWebhookChannelRequest) _then) = __$SetWebhookChannelRequestCopyWithImpl;
@override @useResult
$Res call({
 int channelId
});




}
/// @nodoc
class __$SetWebhookChannelRequestCopyWithImpl<$Res>
    implements _$SetWebhookChannelRequestCopyWith<$Res> {
  __$SetWebhookChannelRequestCopyWithImpl(this._self, this._then);

  final _SetWebhookChannelRequest _self;
  final $Res Function(_SetWebhookChannelRequest) _then;

/// Create a copy of SetWebhookChannelRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? channelId = null,}) {
  return _then(_SetWebhookChannelRequest(
channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
