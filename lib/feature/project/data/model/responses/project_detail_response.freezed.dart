// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project_detail_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProjectDetailResponse {

 int get id;/// 팀에서 빠졌다는 소켓 이벤트를 이 프로젝트의 팀과 맞춰 볼 때 쓴다.
 int get teamId; String get name; String? get description;
/// Create a copy of ProjectDetailResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectDetailResponseCopyWith<ProjectDetailResponse> get copyWith => _$ProjectDetailResponseCopyWithImpl<ProjectDetailResponse>(this as ProjectDetailResponse, _$identity);

  /// Serializes this ProjectDetailResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectDetailResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.teamId, teamId) || other.teamId == teamId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,teamId,name,description);

@override
String toString() {
  return 'ProjectDetailResponse(id: $id, teamId: $teamId, name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class $ProjectDetailResponseCopyWith<$Res>  {
  factory $ProjectDetailResponseCopyWith(ProjectDetailResponse value, $Res Function(ProjectDetailResponse) _then) = _$ProjectDetailResponseCopyWithImpl;
@useResult
$Res call({
 int id, int teamId, String name, String? description
});




}
/// @nodoc
class _$ProjectDetailResponseCopyWithImpl<$Res>
    implements $ProjectDetailResponseCopyWith<$Res> {
  _$ProjectDetailResponseCopyWithImpl(this._self, this._then);

  final ProjectDetailResponse _self;
  final $Res Function(ProjectDetailResponse) _then;

/// Create a copy of ProjectDetailResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? teamId = null,Object? name = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,teamId: null == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectDetailResponse].
extension ProjectDetailResponsePatterns on ProjectDetailResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectDetailResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectDetailResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectDetailResponse value)  $default,){
final _that = this;
switch (_that) {
case _ProjectDetailResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectDetailResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectDetailResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int teamId,  String name,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectDetailResponse() when $default != null:
return $default(_that.id,_that.teamId,_that.name,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int teamId,  String name,  String? description)  $default,) {final _that = this;
switch (_that) {
case _ProjectDetailResponse():
return $default(_that.id,_that.teamId,_that.name,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int teamId,  String name,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _ProjectDetailResponse() when $default != null:
return $default(_that.id,_that.teamId,_that.name,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProjectDetailResponse implements ProjectDetailResponse {
  const _ProjectDetailResponse({required this.id, required this.teamId, this.name = '', this.description});
  factory _ProjectDetailResponse.fromJson(Map<String, dynamic> json) => _$ProjectDetailResponseFromJson(json);

@override final  int id;
/// 팀에서 빠졌다는 소켓 이벤트를 이 프로젝트의 팀과 맞춰 볼 때 쓴다.
@override final  int teamId;
@override@JsonKey() final  String name;
@override final  String? description;

/// Create a copy of ProjectDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectDetailResponseCopyWith<_ProjectDetailResponse> get copyWith => __$ProjectDetailResponseCopyWithImpl<_ProjectDetailResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectDetailResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectDetailResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.teamId, teamId) || other.teamId == teamId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,teamId,name,description);

@override
String toString() {
  return 'ProjectDetailResponse(id: $id, teamId: $teamId, name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class _$ProjectDetailResponseCopyWith<$Res> implements $ProjectDetailResponseCopyWith<$Res> {
  factory _$ProjectDetailResponseCopyWith(_ProjectDetailResponse value, $Res Function(_ProjectDetailResponse) _then) = __$ProjectDetailResponseCopyWithImpl;
@override @useResult
$Res call({
 int id, int teamId, String name, String? description
});




}
/// @nodoc
class __$ProjectDetailResponseCopyWithImpl<$Res>
    implements _$ProjectDetailResponseCopyWith<$Res> {
  __$ProjectDetailResponseCopyWithImpl(this._self, this._then);

  final _ProjectDetailResponse _self;
  final $Res Function(_ProjectDetailResponse) _then;

/// Create a copy of ProjectDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? teamId = null,Object? name = null,Object? description = freezed,}) {
  return _then(_ProjectDetailResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,teamId: null == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
