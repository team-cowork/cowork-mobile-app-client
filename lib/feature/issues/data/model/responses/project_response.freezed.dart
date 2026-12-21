// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProjectResponse {

 int get id; String get name;/// 프로젝트가 속한 팀. 저장소 연결 화면이 팀 GitHub App 설치와 채널 목록에 쓴다.
/// 서버는 늘 주지만, 이슈 탭이 같은 모델을 쓰고 이 값이 없어도 동작하게 nullable 로 둔다.
 int? get teamId;
/// Create a copy of ProjectResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectResponseCopyWith<ProjectResponse> get copyWith => _$ProjectResponseCopyWithImpl<ProjectResponse>(this as ProjectResponse, _$identity);

  /// Serializes this ProjectResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.teamId, teamId) || other.teamId == teamId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,teamId);

@override
String toString() {
  return 'ProjectResponse(id: $id, name: $name, teamId: $teamId)';
}


}

/// @nodoc
abstract mixin class $ProjectResponseCopyWith<$Res>  {
  factory $ProjectResponseCopyWith(ProjectResponse value, $Res Function(ProjectResponse) _then) = _$ProjectResponseCopyWithImpl;
@useResult
$Res call({
 int id, String name, int? teamId
});




}
/// @nodoc
class _$ProjectResponseCopyWithImpl<$Res>
    implements $ProjectResponseCopyWith<$Res> {
  _$ProjectResponseCopyWithImpl(this._self, this._then);

  final ProjectResponse _self;
  final $Res Function(ProjectResponse) _then;

/// Create a copy of ProjectResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? teamId = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,teamId: freezed == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectResponse].
extension ProjectResponsePatterns on ProjectResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectResponse value)  $default,){
final _that = this;
switch (_that) {
case _ProjectResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  int? teamId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectResponse() when $default != null:
return $default(_that.id,_that.name,_that.teamId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  int? teamId)  $default,) {final _that = this;
switch (_that) {
case _ProjectResponse():
return $default(_that.id,_that.name,_that.teamId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  int? teamId)?  $default,) {final _that = this;
switch (_that) {
case _ProjectResponse() when $default != null:
return $default(_that.id,_that.name,_that.teamId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProjectResponse implements ProjectResponse {
  const _ProjectResponse({required this.id, this.name = '', this.teamId});
  factory _ProjectResponse.fromJson(Map<String, dynamic> json) => _$ProjectResponseFromJson(json);

@override final  int id;
@override@JsonKey() final  String name;
/// 프로젝트가 속한 팀. 저장소 연결 화면이 팀 GitHub App 설치와 채널 목록에 쓴다.
/// 서버는 늘 주지만, 이슈 탭이 같은 모델을 쓰고 이 값이 없어도 동작하게 nullable 로 둔다.
@override final  int? teamId;

/// Create a copy of ProjectResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectResponseCopyWith<_ProjectResponse> get copyWith => __$ProjectResponseCopyWithImpl<_ProjectResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.teamId, teamId) || other.teamId == teamId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,teamId);

@override
String toString() {
  return 'ProjectResponse(id: $id, name: $name, teamId: $teamId)';
}


}

/// @nodoc
abstract mixin class _$ProjectResponseCopyWith<$Res> implements $ProjectResponseCopyWith<$Res> {
  factory _$ProjectResponseCopyWith(_ProjectResponse value, $Res Function(_ProjectResponse) _then) = __$ProjectResponseCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, int? teamId
});




}
/// @nodoc
class __$ProjectResponseCopyWithImpl<$Res>
    implements _$ProjectResponseCopyWith<$Res> {
  __$ProjectResponseCopyWithImpl(this._self, this._then);

  final _ProjectResponse _self;
  final $Res Function(_ProjectResponse) _then;

/// Create a copy of ProjectResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? teamId = freezed,}) {
  return _then(_ProjectResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,teamId: freezed == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
