// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'embed_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EmbedResponse {

 String get url; String? get siteName; String? get title; String? get description;/// 사이트가 정한 대표 이미지(`og:image`) 원본 주소.
 String? get imageUrl;/// 사이트가 정한 대표 색. `#RRGGBB` 꼴이다.
 String? get color;
/// Create a copy of EmbedResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmbedResponseCopyWith<EmbedResponse> get copyWith => _$EmbedResponseCopyWithImpl<EmbedResponse>(this as EmbedResponse, _$identity);

  /// Serializes this EmbedResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmbedResponse&&(identical(other.url, url) || other.url == url)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,url,siteName,title,description,imageUrl,color);

@override
String toString() {
  return 'EmbedResponse(url: $url, siteName: $siteName, title: $title, description: $description, imageUrl: $imageUrl, color: $color)';
}


}

/// @nodoc
abstract mixin class $EmbedResponseCopyWith<$Res>  {
  factory $EmbedResponseCopyWith(EmbedResponse value, $Res Function(EmbedResponse) _then) = _$EmbedResponseCopyWithImpl;
@useResult
$Res call({
 String url, String? siteName, String? title, String? description, String? imageUrl, String? color
});




}
/// @nodoc
class _$EmbedResponseCopyWithImpl<$Res>
    implements $EmbedResponseCopyWith<$Res> {
  _$EmbedResponseCopyWithImpl(this._self, this._then);

  final EmbedResponse _self;
  final $Res Function(EmbedResponse) _then;

/// Create a copy of EmbedResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? siteName = freezed,Object? title = freezed,Object? description = freezed,Object? imageUrl = freezed,Object? color = freezed,}) {
  return _then(_self.copyWith(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,siteName: freezed == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EmbedResponse].
extension EmbedResponsePatterns on EmbedResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmbedResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmbedResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmbedResponse value)  $default,){
final _that = this;
switch (_that) {
case _EmbedResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmbedResponse value)?  $default,){
final _that = this;
switch (_that) {
case _EmbedResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String? siteName,  String? title,  String? description,  String? imageUrl,  String? color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmbedResponse() when $default != null:
return $default(_that.url,_that.siteName,_that.title,_that.description,_that.imageUrl,_that.color);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String? siteName,  String? title,  String? description,  String? imageUrl,  String? color)  $default,) {final _that = this;
switch (_that) {
case _EmbedResponse():
return $default(_that.url,_that.siteName,_that.title,_that.description,_that.imageUrl,_that.color);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String? siteName,  String? title,  String? description,  String? imageUrl,  String? color)?  $default,) {final _that = this;
switch (_that) {
case _EmbedResponse() when $default != null:
return $default(_that.url,_that.siteName,_that.title,_that.description,_that.imageUrl,_that.color);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(checked: true)
class _EmbedResponse implements EmbedResponse {
  const _EmbedResponse({required this.url, this.siteName, this.title, this.description, this.imageUrl, this.color});
  factory _EmbedResponse.fromJson(Map<String, dynamic> json) => _$EmbedResponseFromJson(json);

@override final  String url;
@override final  String? siteName;
@override final  String? title;
@override final  String? description;
/// 사이트가 정한 대표 이미지(`og:image`) 원본 주소.
@override final  String? imageUrl;
/// 사이트가 정한 대표 색. `#RRGGBB` 꼴이다.
@override final  String? color;

/// Create a copy of EmbedResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmbedResponseCopyWith<_EmbedResponse> get copyWith => __$EmbedResponseCopyWithImpl<_EmbedResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EmbedResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmbedResponse&&(identical(other.url, url) || other.url == url)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,url,siteName,title,description,imageUrl,color);

@override
String toString() {
  return 'EmbedResponse(url: $url, siteName: $siteName, title: $title, description: $description, imageUrl: $imageUrl, color: $color)';
}


}

/// @nodoc
abstract mixin class _$EmbedResponseCopyWith<$Res> implements $EmbedResponseCopyWith<$Res> {
  factory _$EmbedResponseCopyWith(_EmbedResponse value, $Res Function(_EmbedResponse) _then) = __$EmbedResponseCopyWithImpl;
@override @useResult
$Res call({
 String url, String? siteName, String? title, String? description, String? imageUrl, String? color
});




}
/// @nodoc
class __$EmbedResponseCopyWithImpl<$Res>
    implements _$EmbedResponseCopyWith<$Res> {
  __$EmbedResponseCopyWithImpl(this._self, this._then);

  final _EmbedResponse _self;
  final $Res Function(_EmbedResponse) _then;

/// Create a copy of EmbedResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? siteName = freezed,Object? title = freezed,Object? description = freezed,Object? imageUrl = freezed,Object? color = freezed,}) {
  return _then(_EmbedResponse(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,siteName: freezed == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
