// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_participants_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VoiceParticipantsResponse {

 List<VoiceParticipantResponse> get participants;
/// Create a copy of VoiceParticipantsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceParticipantsResponseCopyWith<VoiceParticipantsResponse> get copyWith => _$VoiceParticipantsResponseCopyWithImpl<VoiceParticipantsResponse>(this as VoiceParticipantsResponse, _$identity);

  /// Serializes this VoiceParticipantsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceParticipantsResponse&&const DeepCollectionEquality().equals(other.participants, participants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(participants));

@override
String toString() {
  return 'VoiceParticipantsResponse(participants: $participants)';
}


}

/// @nodoc
abstract mixin class $VoiceParticipantsResponseCopyWith<$Res>  {
  factory $VoiceParticipantsResponseCopyWith(VoiceParticipantsResponse value, $Res Function(VoiceParticipantsResponse) _then) = _$VoiceParticipantsResponseCopyWithImpl;
@useResult
$Res call({
 List<VoiceParticipantResponse> participants
});




}
/// @nodoc
class _$VoiceParticipantsResponseCopyWithImpl<$Res>
    implements $VoiceParticipantsResponseCopyWith<$Res> {
  _$VoiceParticipantsResponseCopyWithImpl(this._self, this._then);

  final VoiceParticipantsResponse _self;
  final $Res Function(VoiceParticipantsResponse) _then;

/// Create a copy of VoiceParticipantsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? participants = null,}) {
  return _then(_self.copyWith(
participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<VoiceParticipantResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [VoiceParticipantsResponse].
extension VoiceParticipantsResponsePatterns on VoiceParticipantsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceParticipantsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceParticipantsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceParticipantsResponse value)  $default,){
final _that = this;
switch (_that) {
case _VoiceParticipantsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceParticipantsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceParticipantsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<VoiceParticipantResponse> participants)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceParticipantsResponse() when $default != null:
return $default(_that.participants);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<VoiceParticipantResponse> participants)  $default,) {final _that = this;
switch (_that) {
case _VoiceParticipantsResponse():
return $default(_that.participants);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<VoiceParticipantResponse> participants)?  $default,) {final _that = this;
switch (_that) {
case _VoiceParticipantsResponse() when $default != null:
return $default(_that.participants);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VoiceParticipantsResponse implements VoiceParticipantsResponse {
  const _VoiceParticipantsResponse({final  List<VoiceParticipantResponse> participants = const []}): _participants = participants;
  factory _VoiceParticipantsResponse.fromJson(Map<String, dynamic> json) => _$VoiceParticipantsResponseFromJson(json);

 final  List<VoiceParticipantResponse> _participants;
@override@JsonKey() List<VoiceParticipantResponse> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}


/// Create a copy of VoiceParticipantsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceParticipantsResponseCopyWith<_VoiceParticipantsResponse> get copyWith => __$VoiceParticipantsResponseCopyWithImpl<_VoiceParticipantsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VoiceParticipantsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceParticipantsResponse&&const DeepCollectionEquality().equals(other._participants, _participants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_participants));

@override
String toString() {
  return 'VoiceParticipantsResponse(participants: $participants)';
}


}

/// @nodoc
abstract mixin class _$VoiceParticipantsResponseCopyWith<$Res> implements $VoiceParticipantsResponseCopyWith<$Res> {
  factory _$VoiceParticipantsResponseCopyWith(_VoiceParticipantsResponse value, $Res Function(_VoiceParticipantsResponse) _then) = __$VoiceParticipantsResponseCopyWithImpl;
@override @useResult
$Res call({
 List<VoiceParticipantResponse> participants
});




}
/// @nodoc
class __$VoiceParticipantsResponseCopyWithImpl<$Res>
    implements _$VoiceParticipantsResponseCopyWith<$Res> {
  __$VoiceParticipantsResponseCopyWithImpl(this._self, this._then);

  final _VoiceParticipantsResponse _self;
  final $Res Function(_VoiceParticipantsResponse) _then;

/// Create a copy of VoiceParticipantsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? participants = null,}) {
  return _then(_VoiceParticipantsResponse(
participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<VoiceParticipantResponse>,
  ));
}


}


/// @nodoc
mixin _$VoiceParticipantResponse {

 int get userId;
/// Create a copy of VoiceParticipantResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceParticipantResponseCopyWith<VoiceParticipantResponse> get copyWith => _$VoiceParticipantResponseCopyWithImpl<VoiceParticipantResponse>(this as VoiceParticipantResponse, _$identity);

  /// Serializes this VoiceParticipantResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceParticipantResponse&&(identical(other.userId, userId) || other.userId == userId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId);

@override
String toString() {
  return 'VoiceParticipantResponse(userId: $userId)';
}


}

/// @nodoc
abstract mixin class $VoiceParticipantResponseCopyWith<$Res>  {
  factory $VoiceParticipantResponseCopyWith(VoiceParticipantResponse value, $Res Function(VoiceParticipantResponse) _then) = _$VoiceParticipantResponseCopyWithImpl;
@useResult
$Res call({
 int userId
});




}
/// @nodoc
class _$VoiceParticipantResponseCopyWithImpl<$Res>
    implements $VoiceParticipantResponseCopyWith<$Res> {
  _$VoiceParticipantResponseCopyWithImpl(this._self, this._then);

  final VoiceParticipantResponse _self;
  final $Res Function(VoiceParticipantResponse) _then;

/// Create a copy of VoiceParticipantResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [VoiceParticipantResponse].
extension VoiceParticipantResponsePatterns on VoiceParticipantResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceParticipantResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceParticipantResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceParticipantResponse value)  $default,){
final _that = this;
switch (_that) {
case _VoiceParticipantResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceParticipantResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceParticipantResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int userId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceParticipantResponse() when $default != null:
return $default(_that.userId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int userId)  $default,) {final _that = this;
switch (_that) {
case _VoiceParticipantResponse():
return $default(_that.userId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int userId)?  $default,) {final _that = this;
switch (_that) {
case _VoiceParticipantResponse() when $default != null:
return $default(_that.userId);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _VoiceParticipantResponse implements VoiceParticipantResponse {
  const _VoiceParticipantResponse({required this.userId});
  factory _VoiceParticipantResponse.fromJson(Map<String, dynamic> json) => _$VoiceParticipantResponseFromJson(json);

@override final  int userId;

/// Create a copy of VoiceParticipantResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceParticipantResponseCopyWith<_VoiceParticipantResponse> get copyWith => __$VoiceParticipantResponseCopyWithImpl<_VoiceParticipantResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VoiceParticipantResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceParticipantResponse&&(identical(other.userId, userId) || other.userId == userId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId);

@override
String toString() {
  return 'VoiceParticipantResponse(userId: $userId)';
}


}

/// @nodoc
abstract mixin class _$VoiceParticipantResponseCopyWith<$Res> implements $VoiceParticipantResponseCopyWith<$Res> {
  factory _$VoiceParticipantResponseCopyWith(_VoiceParticipantResponse value, $Res Function(_VoiceParticipantResponse) _then) = __$VoiceParticipantResponseCopyWithImpl;
@override @useResult
$Res call({
 int userId
});




}
/// @nodoc
class __$VoiceParticipantResponseCopyWithImpl<$Res>
    implements _$VoiceParticipantResponseCopyWith<$Res> {
  __$VoiceParticipantResponseCopyWithImpl(this._self, this._then);

  final _VoiceParticipantResponse _self;
  final $Res Function(_VoiceParticipantResponse) _then;

/// Create a copy of VoiceParticipantResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,}) {
  return _then(_VoiceParticipantResponse(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
