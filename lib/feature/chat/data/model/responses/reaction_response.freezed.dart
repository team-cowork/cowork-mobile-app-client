// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reaction_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReactionResponse {

 String get emoji;@JsonKey(readValue: _readCount) int get count;/// 내가 이 이모지로 반응했는지.
 bool get myReaction;/// 반응한 사람 id. 소켓 `message` payload 에만 있고 목록 조회 응답에는 없다.
 List<int>? get userIds;
/// Create a copy of ReactionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReactionResponseCopyWith<ReactionResponse> get copyWith => _$ReactionResponseCopyWithImpl<ReactionResponse>(this as ReactionResponse, _$identity);

  /// Serializes this ReactionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReactionResponse&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.count, count) || other.count == count)&&(identical(other.myReaction, myReaction) || other.myReaction == myReaction)&&const DeepCollectionEquality().equals(other.userIds, userIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji,count,myReaction,const DeepCollectionEquality().hash(userIds));

@override
String toString() {
  return 'ReactionResponse(emoji: $emoji, count: $count, myReaction: $myReaction, userIds: $userIds)';
}


}

/// @nodoc
abstract mixin class $ReactionResponseCopyWith<$Res>  {
  factory $ReactionResponseCopyWith(ReactionResponse value, $Res Function(ReactionResponse) _then) = _$ReactionResponseCopyWithImpl;
@useResult
$Res call({
 String emoji,@JsonKey(readValue: _readCount) int count, bool myReaction, List<int>? userIds
});




}
/// @nodoc
class _$ReactionResponseCopyWithImpl<$Res>
    implements $ReactionResponseCopyWith<$Res> {
  _$ReactionResponseCopyWithImpl(this._self, this._then);

  final ReactionResponse _self;
  final $Res Function(ReactionResponse) _then;

/// Create a copy of ReactionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emoji = null,Object? count = null,Object? myReaction = null,Object? userIds = freezed,}) {
  return _then(_self.copyWith(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,myReaction: null == myReaction ? _self.myReaction : myReaction // ignore: cast_nullable_to_non_nullable
as bool,userIds: freezed == userIds ? _self.userIds : userIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReactionResponse].
extension ReactionResponsePatterns on ReactionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReactionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReactionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReactionResponse value)  $default,){
final _that = this;
switch (_that) {
case _ReactionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReactionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ReactionResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String emoji, @JsonKey(readValue: _readCount)  int count,  bool myReaction,  List<int>? userIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReactionResponse() when $default != null:
return $default(_that.emoji,_that.count,_that.myReaction,_that.userIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String emoji, @JsonKey(readValue: _readCount)  int count,  bool myReaction,  List<int>? userIds)  $default,) {final _that = this;
switch (_that) {
case _ReactionResponse():
return $default(_that.emoji,_that.count,_that.myReaction,_that.userIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String emoji, @JsonKey(readValue: _readCount)  int count,  bool myReaction,  List<int>? userIds)?  $default,) {final _that = this;
switch (_that) {
case _ReactionResponse() when $default != null:
return $default(_that.emoji,_that.count,_that.myReaction,_that.userIds);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(checked: true)
class _ReactionResponse implements ReactionResponse {
  const _ReactionResponse({required this.emoji, @JsonKey(readValue: _readCount) this.count = 0, this.myReaction = false, final  List<int>? userIds}): _userIds = userIds;
  factory _ReactionResponse.fromJson(Map<String, dynamic> json) => _$ReactionResponseFromJson(json);

@override final  String emoji;
@override@JsonKey(readValue: _readCount) final  int count;
/// 내가 이 이모지로 반응했는지.
@override@JsonKey() final  bool myReaction;
/// 반응한 사람 id. 소켓 `message` payload 에만 있고 목록 조회 응답에는 없다.
 final  List<int>? _userIds;
/// 반응한 사람 id. 소켓 `message` payload 에만 있고 목록 조회 응답에는 없다.
@override List<int>? get userIds {
  final value = _userIds;
  if (value == null) return null;
  if (_userIds is EqualUnmodifiableListView) return _userIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ReactionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReactionResponseCopyWith<_ReactionResponse> get copyWith => __$ReactionResponseCopyWithImpl<_ReactionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReactionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReactionResponse&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.count, count) || other.count == count)&&(identical(other.myReaction, myReaction) || other.myReaction == myReaction)&&const DeepCollectionEquality().equals(other._userIds, _userIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji,count,myReaction,const DeepCollectionEquality().hash(_userIds));

@override
String toString() {
  return 'ReactionResponse(emoji: $emoji, count: $count, myReaction: $myReaction, userIds: $userIds)';
}


}

/// @nodoc
abstract mixin class _$ReactionResponseCopyWith<$Res> implements $ReactionResponseCopyWith<$Res> {
  factory _$ReactionResponseCopyWith(_ReactionResponse value, $Res Function(_ReactionResponse) _then) = __$ReactionResponseCopyWithImpl;
@override @useResult
$Res call({
 String emoji,@JsonKey(readValue: _readCount) int count, bool myReaction, List<int>? userIds
});




}
/// @nodoc
class __$ReactionResponseCopyWithImpl<$Res>
    implements _$ReactionResponseCopyWith<$Res> {
  __$ReactionResponseCopyWithImpl(this._self, this._then);

  final _ReactionResponse _self;
  final $Res Function(_ReactionResponse) _then;

/// Create a copy of ReactionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? emoji = null,Object? count = null,Object? myReaction = null,Object? userIds = freezed,}) {
  return _then(_ReactionResponse(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,myReaction: null == myReaction ? _self.myReaction : myReaction // ignore: cast_nullable_to_non_nullable
as bool,userIds: freezed == userIds ? _self._userIds : userIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}


}

// dart format on
