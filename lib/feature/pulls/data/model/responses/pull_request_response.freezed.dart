// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pull_request_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PullRequestResponse {

 int get number; String get title; String? get body; String get author; String get state; bool? get mergeable;/// `APPROVED` 또는 `CHANGES_REQUESTED`.
 String? get reviewDecision; String get headRef; String get baseRef; String get htmlUrl;
/// Create a copy of PullRequestResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PullRequestResponseCopyWith<PullRequestResponse> get copyWith => _$PullRequestResponseCopyWithImpl<PullRequestResponse>(this as PullRequestResponse, _$identity);

  /// Serializes this PullRequestResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PullRequestResponse&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.author, author) || other.author == author)&&(identical(other.state, state) || other.state == state)&&(identical(other.mergeable, mergeable) || other.mergeable == mergeable)&&(identical(other.reviewDecision, reviewDecision) || other.reviewDecision == reviewDecision)&&(identical(other.headRef, headRef) || other.headRef == headRef)&&(identical(other.baseRef, baseRef) || other.baseRef == baseRef)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,number,title,body,author,state,mergeable,reviewDecision,headRef,baseRef,htmlUrl);

@override
String toString() {
  return 'PullRequestResponse(number: $number, title: $title, body: $body, author: $author, state: $state, mergeable: $mergeable, reviewDecision: $reviewDecision, headRef: $headRef, baseRef: $baseRef, htmlUrl: $htmlUrl)';
}


}

/// @nodoc
abstract mixin class $PullRequestResponseCopyWith<$Res>  {
  factory $PullRequestResponseCopyWith(PullRequestResponse value, $Res Function(PullRequestResponse) _then) = _$PullRequestResponseCopyWithImpl;
@useResult
$Res call({
 int number, String title, String? body, String author, String state, bool? mergeable, String? reviewDecision, String headRef, String baseRef, String htmlUrl
});




}
/// @nodoc
class _$PullRequestResponseCopyWithImpl<$Res>
    implements $PullRequestResponseCopyWith<$Res> {
  _$PullRequestResponseCopyWithImpl(this._self, this._then);

  final PullRequestResponse _self;
  final $Res Function(PullRequestResponse) _then;

/// Create a copy of PullRequestResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? title = null,Object? body = freezed,Object? author = null,Object? state = null,Object? mergeable = freezed,Object? reviewDecision = freezed,Object? headRef = null,Object? baseRef = null,Object? htmlUrl = null,}) {
  return _then(_self.copyWith(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,mergeable: freezed == mergeable ? _self.mergeable : mergeable // ignore: cast_nullable_to_non_nullable
as bool?,reviewDecision: freezed == reviewDecision ? _self.reviewDecision : reviewDecision // ignore: cast_nullable_to_non_nullable
as String?,headRef: null == headRef ? _self.headRef : headRef // ignore: cast_nullable_to_non_nullable
as String,baseRef: null == baseRef ? _self.baseRef : baseRef // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PullRequestResponse].
extension PullRequestResponsePatterns on PullRequestResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PullRequestResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PullRequestResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PullRequestResponse value)  $default,){
final _that = this;
switch (_that) {
case _PullRequestResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PullRequestResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PullRequestResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int number,  String title,  String? body,  String author,  String state,  bool? mergeable,  String? reviewDecision,  String headRef,  String baseRef,  String htmlUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PullRequestResponse() when $default != null:
return $default(_that.number,_that.title,_that.body,_that.author,_that.state,_that.mergeable,_that.reviewDecision,_that.headRef,_that.baseRef,_that.htmlUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int number,  String title,  String? body,  String author,  String state,  bool? mergeable,  String? reviewDecision,  String headRef,  String baseRef,  String htmlUrl)  $default,) {final _that = this;
switch (_that) {
case _PullRequestResponse():
return $default(_that.number,_that.title,_that.body,_that.author,_that.state,_that.mergeable,_that.reviewDecision,_that.headRef,_that.baseRef,_that.htmlUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int number,  String title,  String? body,  String author,  String state,  bool? mergeable,  String? reviewDecision,  String headRef,  String baseRef,  String htmlUrl)?  $default,) {final _that = this;
switch (_that) {
case _PullRequestResponse() when $default != null:
return $default(_that.number,_that.title,_that.body,_that.author,_that.state,_that.mergeable,_that.reviewDecision,_that.headRef,_that.baseRef,_that.htmlUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PullRequestResponse implements PullRequestResponse {
  const _PullRequestResponse({required this.number, this.title = '', this.body, this.author = '', this.state = 'open', this.mergeable, this.reviewDecision, this.headRef = '', this.baseRef = '', this.htmlUrl = ''});
  factory _PullRequestResponse.fromJson(Map<String, dynamic> json) => _$PullRequestResponseFromJson(json);

@override final  int number;
@override@JsonKey() final  String title;
@override final  String? body;
@override@JsonKey() final  String author;
@override@JsonKey() final  String state;
@override final  bool? mergeable;
/// `APPROVED` 또는 `CHANGES_REQUESTED`.
@override final  String? reviewDecision;
@override@JsonKey() final  String headRef;
@override@JsonKey() final  String baseRef;
@override@JsonKey() final  String htmlUrl;

/// Create a copy of PullRequestResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PullRequestResponseCopyWith<_PullRequestResponse> get copyWith => __$PullRequestResponseCopyWithImpl<_PullRequestResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PullRequestResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PullRequestResponse&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.author, author) || other.author == author)&&(identical(other.state, state) || other.state == state)&&(identical(other.mergeable, mergeable) || other.mergeable == mergeable)&&(identical(other.reviewDecision, reviewDecision) || other.reviewDecision == reviewDecision)&&(identical(other.headRef, headRef) || other.headRef == headRef)&&(identical(other.baseRef, baseRef) || other.baseRef == baseRef)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,number,title,body,author,state,mergeable,reviewDecision,headRef,baseRef,htmlUrl);

@override
String toString() {
  return 'PullRequestResponse(number: $number, title: $title, body: $body, author: $author, state: $state, mergeable: $mergeable, reviewDecision: $reviewDecision, headRef: $headRef, baseRef: $baseRef, htmlUrl: $htmlUrl)';
}


}

/// @nodoc
abstract mixin class _$PullRequestResponseCopyWith<$Res> implements $PullRequestResponseCopyWith<$Res> {
  factory _$PullRequestResponseCopyWith(_PullRequestResponse value, $Res Function(_PullRequestResponse) _then) = __$PullRequestResponseCopyWithImpl;
@override @useResult
$Res call({
 int number, String title, String? body, String author, String state, bool? mergeable, String? reviewDecision, String headRef, String baseRef, String htmlUrl
});




}
/// @nodoc
class __$PullRequestResponseCopyWithImpl<$Res>
    implements _$PullRequestResponseCopyWith<$Res> {
  __$PullRequestResponseCopyWithImpl(this._self, this._then);

  final _PullRequestResponse _self;
  final $Res Function(_PullRequestResponse) _then;

/// Create a copy of PullRequestResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? title = null,Object? body = freezed,Object? author = null,Object? state = null,Object? mergeable = freezed,Object? reviewDecision = freezed,Object? headRef = null,Object? baseRef = null,Object? htmlUrl = null,}) {
  return _then(_PullRequestResponse(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,mergeable: freezed == mergeable ? _self.mergeable : mergeable // ignore: cast_nullable_to_non_nullable
as bool?,reviewDecision: freezed == reviewDecision ? _self.reviewDecision : reviewDecision // ignore: cast_nullable_to_non_nullable
as String?,headRef: null == headRef ? _self.headRef : headRef // ignore: cast_nullable_to_non_nullable
as String,baseRef: null == baseRef ? _self.baseRef : baseRef // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
