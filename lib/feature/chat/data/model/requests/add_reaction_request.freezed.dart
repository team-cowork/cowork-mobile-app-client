// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_reaction_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddReactionRequest {

 String get emoji;
/// Create a copy of AddReactionRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddReactionRequestCopyWith<AddReactionRequest> get copyWith => _$AddReactionRequestCopyWithImpl<AddReactionRequest>(this as AddReactionRequest, _$identity);

  /// Serializes this AddReactionRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddReactionRequest&&(identical(other.emoji, emoji) || other.emoji == emoji));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji);

@override
String toString() {
  return 'AddReactionRequest(emoji: $emoji)';
}


}

/// @nodoc
abstract mixin class $AddReactionRequestCopyWith<$Res>  {
  factory $AddReactionRequestCopyWith(AddReactionRequest value, $Res Function(AddReactionRequest) _then) = _$AddReactionRequestCopyWithImpl;
@useResult
$Res call({
 String emoji
});




}
/// @nodoc
class _$AddReactionRequestCopyWithImpl<$Res>
    implements $AddReactionRequestCopyWith<$Res> {
  _$AddReactionRequestCopyWithImpl(this._self, this._then);

  final AddReactionRequest _self;
  final $Res Function(AddReactionRequest) _then;

/// Create a copy of AddReactionRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emoji = null,}) {
  return _then(_self.copyWith(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AddReactionRequest].
extension AddReactionRequestPatterns on AddReactionRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddReactionRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddReactionRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddReactionRequest value)  $default,){
final _that = this;
switch (_that) {
case _AddReactionRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddReactionRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AddReactionRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String emoji)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddReactionRequest() when $default != null:
return $default(_that.emoji);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String emoji)  $default,) {final _that = this;
switch (_that) {
case _AddReactionRequest():
return $default(_that.emoji);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String emoji)?  $default,) {final _that = this;
switch (_that) {
case _AddReactionRequest() when $default != null:
return $default(_that.emoji);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(createFactory: false)
class _AddReactionRequest implements AddReactionRequest {
  const _AddReactionRequest({required this.emoji});
  

@override final  String emoji;

/// Create a copy of AddReactionRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddReactionRequestCopyWith<_AddReactionRequest> get copyWith => __$AddReactionRequestCopyWithImpl<_AddReactionRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddReactionRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddReactionRequest&&(identical(other.emoji, emoji) || other.emoji == emoji));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji);

@override
String toString() {
  return 'AddReactionRequest(emoji: $emoji)';
}


}

/// @nodoc
abstract mixin class _$AddReactionRequestCopyWith<$Res> implements $AddReactionRequestCopyWith<$Res> {
  factory _$AddReactionRequestCopyWith(_AddReactionRequest value, $Res Function(_AddReactionRequest) _then) = __$AddReactionRequestCopyWithImpl;
@override @useResult
$Res call({
 String emoji
});




}
/// @nodoc
class __$AddReactionRequestCopyWithImpl<$Res>
    implements _$AddReactionRequestCopyWith<$Res> {
  __$AddReactionRequestCopyWithImpl(this._self, this._then);

  final _AddReactionRequest _self;
  final $Res Function(_AddReactionRequest) _then;

/// Create a copy of AddReactionRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? emoji = null,}) {
  return _then(_AddReactionRequest(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
