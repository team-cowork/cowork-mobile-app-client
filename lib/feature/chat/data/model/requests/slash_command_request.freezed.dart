// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'slash_command_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SlashCommandRequest {

/// 지금 서버가 받는 커맨드는 `github.issue.create` 하나다.
 String get command; GithubIssueCommandPayload get payload;
/// Create a copy of SlashCommandRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SlashCommandRequestCopyWith<SlashCommandRequest> get copyWith => _$SlashCommandRequestCopyWithImpl<SlashCommandRequest>(this as SlashCommandRequest, _$identity);

  /// Serializes this SlashCommandRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SlashCommandRequest&&(identical(other.command, command) || other.command == command)&&(identical(other.payload, payload) || other.payload == payload));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,command,payload);

@override
String toString() {
  return 'SlashCommandRequest(command: $command, payload: $payload)';
}


}

/// @nodoc
abstract mixin class $SlashCommandRequestCopyWith<$Res>  {
  factory $SlashCommandRequestCopyWith(SlashCommandRequest value, $Res Function(SlashCommandRequest) _then) = _$SlashCommandRequestCopyWithImpl;
@useResult
$Res call({
 String command, GithubIssueCommandPayload payload
});


$GithubIssueCommandPayloadCopyWith<$Res> get payload;

}
/// @nodoc
class _$SlashCommandRequestCopyWithImpl<$Res>
    implements $SlashCommandRequestCopyWith<$Res> {
  _$SlashCommandRequestCopyWithImpl(this._self, this._then);

  final SlashCommandRequest _self;
  final $Res Function(SlashCommandRequest) _then;

/// Create a copy of SlashCommandRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? command = null,Object? payload = null,}) {
  return _then(_self.copyWith(
command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as GithubIssueCommandPayload,
  ));
}
/// Create a copy of SlashCommandRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubIssueCommandPayloadCopyWith<$Res> get payload {
  
  return $GithubIssueCommandPayloadCopyWith<$Res>(_self.payload, (value) {
    return _then(_self.copyWith(payload: value));
  });
}
}


/// Adds pattern-matching-related methods to [SlashCommandRequest].
extension SlashCommandRequestPatterns on SlashCommandRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SlashCommandRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SlashCommandRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SlashCommandRequest value)  $default,){
final _that = this;
switch (_that) {
case _SlashCommandRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SlashCommandRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SlashCommandRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String command,  GithubIssueCommandPayload payload)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SlashCommandRequest() when $default != null:
return $default(_that.command,_that.payload);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String command,  GithubIssueCommandPayload payload)  $default,) {final _that = this;
switch (_that) {
case _SlashCommandRequest():
return $default(_that.command,_that.payload);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String command,  GithubIssueCommandPayload payload)?  $default,) {final _that = this;
switch (_that) {
case _SlashCommandRequest() when $default != null:
return $default(_that.command,_that.payload);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true, createFactory: false)
class _SlashCommandRequest implements SlashCommandRequest {
  const _SlashCommandRequest({required this.command, required this.payload});
  

/// 지금 서버가 받는 커맨드는 `github.issue.create` 하나다.
@override final  String command;
@override final  GithubIssueCommandPayload payload;

/// Create a copy of SlashCommandRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SlashCommandRequestCopyWith<_SlashCommandRequest> get copyWith => __$SlashCommandRequestCopyWithImpl<_SlashCommandRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SlashCommandRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SlashCommandRequest&&(identical(other.command, command) || other.command == command)&&(identical(other.payload, payload) || other.payload == payload));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,command,payload);

@override
String toString() {
  return 'SlashCommandRequest(command: $command, payload: $payload)';
}


}

/// @nodoc
abstract mixin class _$SlashCommandRequestCopyWith<$Res> implements $SlashCommandRequestCopyWith<$Res> {
  factory _$SlashCommandRequestCopyWith(_SlashCommandRequest value, $Res Function(_SlashCommandRequest) _then) = __$SlashCommandRequestCopyWithImpl;
@override @useResult
$Res call({
 String command, GithubIssueCommandPayload payload
});


@override $GithubIssueCommandPayloadCopyWith<$Res> get payload;

}
/// @nodoc
class __$SlashCommandRequestCopyWithImpl<$Res>
    implements _$SlashCommandRequestCopyWith<$Res> {
  __$SlashCommandRequestCopyWithImpl(this._self, this._then);

  final _SlashCommandRequest _self;
  final $Res Function(_SlashCommandRequest) _then;

/// Create a copy of SlashCommandRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? command = null,Object? payload = null,}) {
  return _then(_SlashCommandRequest(
command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as GithubIssueCommandPayload,
  ));
}

/// Create a copy of SlashCommandRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubIssueCommandPayloadCopyWith<$Res> get payload {
  
  return $GithubIssueCommandPayloadCopyWith<$Res>(_self.payload, (value) {
    return _then(_self.copyWith(payload: value));
  });
}
}

/// @nodoc
mixin _$GithubIssueCommandPayload {

 int get projectId; String get title; String? get body;
/// Create a copy of GithubIssueCommandPayload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubIssueCommandPayloadCopyWith<GithubIssueCommandPayload> get copyWith => _$GithubIssueCommandPayloadCopyWithImpl<GithubIssueCommandPayload>(this as GithubIssueCommandPayload, _$identity);

  /// Serializes this GithubIssueCommandPayload to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubIssueCommandPayload&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,projectId,title,body);

@override
String toString() {
  return 'GithubIssueCommandPayload(projectId: $projectId, title: $title, body: $body)';
}


}

/// @nodoc
abstract mixin class $GithubIssueCommandPayloadCopyWith<$Res>  {
  factory $GithubIssueCommandPayloadCopyWith(GithubIssueCommandPayload value, $Res Function(GithubIssueCommandPayload) _then) = _$GithubIssueCommandPayloadCopyWithImpl;
@useResult
$Res call({
 int projectId, String title, String? body
});




}
/// @nodoc
class _$GithubIssueCommandPayloadCopyWithImpl<$Res>
    implements $GithubIssueCommandPayloadCopyWith<$Res> {
  _$GithubIssueCommandPayloadCopyWithImpl(this._self, this._then);

  final GithubIssueCommandPayload _self;
  final $Res Function(GithubIssueCommandPayload) _then;

/// Create a copy of GithubIssueCommandPayload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? projectId = null,Object? title = null,Object? body = freezed,}) {
  return _then(_self.copyWith(
projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubIssueCommandPayload].
extension GithubIssueCommandPayloadPatterns on GithubIssueCommandPayload {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubIssueCommandPayload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubIssueCommandPayload() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubIssueCommandPayload value)  $default,){
final _that = this;
switch (_that) {
case _GithubIssueCommandPayload():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubIssueCommandPayload value)?  $default,){
final _that = this;
switch (_that) {
case _GithubIssueCommandPayload() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int projectId,  String title,  String? body)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubIssueCommandPayload() when $default != null:
return $default(_that.projectId,_that.title,_that.body);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int projectId,  String title,  String? body)  $default,) {final _that = this;
switch (_that) {
case _GithubIssueCommandPayload():
return $default(_that.projectId,_that.title,_that.body);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int projectId,  String title,  String? body)?  $default,) {final _that = this;
switch (_that) {
case _GithubIssueCommandPayload() when $default != null:
return $default(_that.projectId,_that.title,_that.body);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, createFactory: false)
class _GithubIssueCommandPayload implements GithubIssueCommandPayload {
  const _GithubIssueCommandPayload({required this.projectId, required this.title, this.body});
  

@override final  int projectId;
@override final  String title;
@override final  String? body;

/// Create a copy of GithubIssueCommandPayload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubIssueCommandPayloadCopyWith<_GithubIssueCommandPayload> get copyWith => __$GithubIssueCommandPayloadCopyWithImpl<_GithubIssueCommandPayload>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubIssueCommandPayloadToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubIssueCommandPayload&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,projectId,title,body);

@override
String toString() {
  return 'GithubIssueCommandPayload(projectId: $projectId, title: $title, body: $body)';
}


}

/// @nodoc
abstract mixin class _$GithubIssueCommandPayloadCopyWith<$Res> implements $GithubIssueCommandPayloadCopyWith<$Res> {
  factory _$GithubIssueCommandPayloadCopyWith(_GithubIssueCommandPayload value, $Res Function(_GithubIssueCommandPayload) _then) = __$GithubIssueCommandPayloadCopyWithImpl;
@override @useResult
$Res call({
 int projectId, String title, String? body
});




}
/// @nodoc
class __$GithubIssueCommandPayloadCopyWithImpl<$Res>
    implements _$GithubIssueCommandPayloadCopyWith<$Res> {
  __$GithubIssueCommandPayloadCopyWithImpl(this._self, this._then);

  final _GithubIssueCommandPayload _self;
  final $Res Function(_GithubIssueCommandPayload) _then;

/// Create a copy of GithubIssueCommandPayload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? projectId = null,Object? title = null,Object? body = freezed,}) {
  return _then(_GithubIssueCommandPayload(
projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
