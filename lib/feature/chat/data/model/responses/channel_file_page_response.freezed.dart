// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_file_page_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelFilePageResponse {

 List<ChannelFileResponse> get files;/// 다음 페이지를 읽을 때 `before` 로 보낼 값. 마지막 페이지면 null.
 String? get nextCursor;
/// Create a copy of ChannelFilePageResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelFilePageResponseCopyWith<ChannelFilePageResponse> get copyWith => _$ChannelFilePageResponseCopyWithImpl<ChannelFilePageResponse>(this as ChannelFilePageResponse, _$identity);

  /// Serializes this ChannelFilePageResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelFilePageResponse&&const DeepCollectionEquality().equals(other.files, files)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(files),nextCursor);

@override
String toString() {
  return 'ChannelFilePageResponse(files: $files, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $ChannelFilePageResponseCopyWith<$Res>  {
  factory $ChannelFilePageResponseCopyWith(ChannelFilePageResponse value, $Res Function(ChannelFilePageResponse) _then) = _$ChannelFilePageResponseCopyWithImpl;
@useResult
$Res call({
 List<ChannelFileResponse> files, String? nextCursor
});




}
/// @nodoc
class _$ChannelFilePageResponseCopyWithImpl<$Res>
    implements $ChannelFilePageResponseCopyWith<$Res> {
  _$ChannelFilePageResponseCopyWithImpl(this._self, this._then);

  final ChannelFilePageResponse _self;
  final $Res Function(ChannelFilePageResponse) _then;

/// Create a copy of ChannelFilePageResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? files = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<ChannelFileResponse>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChannelFilePageResponse].
extension ChannelFilePageResponsePatterns on ChannelFilePageResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChannelFilePageResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChannelFilePageResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChannelFilePageResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChannelFilePageResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChannelFilePageResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChannelFilePageResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChannelFileResponse> files,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChannelFilePageResponse() when $default != null:
return $default(_that.files,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChannelFileResponse> files,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _ChannelFilePageResponse():
return $default(_that.files,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChannelFileResponse> files,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _ChannelFilePageResponse() when $default != null:
return $default(_that.files,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(checked: true)
class _ChannelFilePageResponse implements ChannelFilePageResponse {
  const _ChannelFilePageResponse({final  List<ChannelFileResponse> files = const [], this.nextCursor}): _files = files;
  factory _ChannelFilePageResponse.fromJson(Map<String, dynamic> json) => _$ChannelFilePageResponseFromJson(json);

 final  List<ChannelFileResponse> _files;
@override@JsonKey() List<ChannelFileResponse> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
}

/// 다음 페이지를 읽을 때 `before` 로 보낼 값. 마지막 페이지면 null.
@override final  String? nextCursor;

/// Create a copy of ChannelFilePageResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelFilePageResponseCopyWith<_ChannelFilePageResponse> get copyWith => __$ChannelFilePageResponseCopyWithImpl<_ChannelFilePageResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChannelFilePageResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelFilePageResponse&&const DeepCollectionEquality().equals(other._files, _files)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_files),nextCursor);

@override
String toString() {
  return 'ChannelFilePageResponse(files: $files, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$ChannelFilePageResponseCopyWith<$Res> implements $ChannelFilePageResponseCopyWith<$Res> {
  factory _$ChannelFilePageResponseCopyWith(_ChannelFilePageResponse value, $Res Function(_ChannelFilePageResponse) _then) = __$ChannelFilePageResponseCopyWithImpl;
@override @useResult
$Res call({
 List<ChannelFileResponse> files, String? nextCursor
});




}
/// @nodoc
class __$ChannelFilePageResponseCopyWithImpl<$Res>
    implements _$ChannelFilePageResponseCopyWith<$Res> {
  __$ChannelFilePageResponseCopyWithImpl(this._self, this._then);

  final _ChannelFilePageResponse _self;
  final $Res Function(_ChannelFilePageResponse) _then;

/// Create a copy of ChannelFilePageResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? files = null,Object? nextCursor = freezed,}) {
  return _then(_ChannelFilePageResponse(
files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<ChannelFileResponse>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
