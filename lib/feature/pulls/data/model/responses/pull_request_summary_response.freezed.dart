// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pull_request_summary_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PullRequestSummaryResponse {

 int get number; String get title;/// 작성자 GitHub 사용자명.
 String get author; bool get draft; String get htmlUrl; List<String> get labels; DateTime get createdAt;
/// Create a copy of PullRequestSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PullRequestSummaryResponseCopyWith<PullRequestSummaryResponse> get copyWith => _$PullRequestSummaryResponseCopyWithImpl<PullRequestSummaryResponse>(this as PullRequestSummaryResponse, _$identity);

  /// Serializes this PullRequestSummaryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PullRequestSummaryResponse&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&const DeepCollectionEquality().equals(other.labels, labels)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,number,title,author,draft,htmlUrl,const DeepCollectionEquality().hash(labels),createdAt);

@override
String toString() {
  return 'PullRequestSummaryResponse(number: $number, title: $title, author: $author, draft: $draft, htmlUrl: $htmlUrl, labels: $labels, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $PullRequestSummaryResponseCopyWith<$Res>  {
  factory $PullRequestSummaryResponseCopyWith(PullRequestSummaryResponse value, $Res Function(PullRequestSummaryResponse) _then) = _$PullRequestSummaryResponseCopyWithImpl;
@useResult
$Res call({
 int number, String title, String author, bool draft, String htmlUrl, List<String> labels, DateTime createdAt
});




}
/// @nodoc
class _$PullRequestSummaryResponseCopyWithImpl<$Res>
    implements $PullRequestSummaryResponseCopyWith<$Res> {
  _$PullRequestSummaryResponseCopyWithImpl(this._self, this._then);

  final PullRequestSummaryResponse _self;
  final $Res Function(PullRequestSummaryResponse) _then;

/// Create a copy of PullRequestSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? title = null,Object? author = null,Object? draft = null,Object? htmlUrl = null,Object? labels = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as bool,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PullRequestSummaryResponse].
extension PullRequestSummaryResponsePatterns on PullRequestSummaryResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PullRequestSummaryResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PullRequestSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PullRequestSummaryResponse value)  $default,){
final _that = this;
switch (_that) {
case _PullRequestSummaryResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PullRequestSummaryResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PullRequestSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int number,  String title,  String author,  bool draft,  String htmlUrl,  List<String> labels,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PullRequestSummaryResponse() when $default != null:
return $default(_that.number,_that.title,_that.author,_that.draft,_that.htmlUrl,_that.labels,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int number,  String title,  String author,  bool draft,  String htmlUrl,  List<String> labels,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PullRequestSummaryResponse():
return $default(_that.number,_that.title,_that.author,_that.draft,_that.htmlUrl,_that.labels,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int number,  String title,  String author,  bool draft,  String htmlUrl,  List<String> labels,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PullRequestSummaryResponse() when $default != null:
return $default(_that.number,_that.title,_that.author,_that.draft,_that.htmlUrl,_that.labels,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PullRequestSummaryResponse implements PullRequestSummaryResponse {
  const _PullRequestSummaryResponse({required this.number, this.title = '', this.author = '', this.draft = false, this.htmlUrl = '', final  List<String> labels = const [], required this.createdAt}): _labels = labels;
  factory _PullRequestSummaryResponse.fromJson(Map<String, dynamic> json) => _$PullRequestSummaryResponseFromJson(json);

@override final  int number;
@override@JsonKey() final  String title;
/// 작성자 GitHub 사용자명.
@override@JsonKey() final  String author;
@override@JsonKey() final  bool draft;
@override@JsonKey() final  String htmlUrl;
 final  List<String> _labels;
@override@JsonKey() List<String> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}

@override final  DateTime createdAt;

/// Create a copy of PullRequestSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PullRequestSummaryResponseCopyWith<_PullRequestSummaryResponse> get copyWith => __$PullRequestSummaryResponseCopyWithImpl<_PullRequestSummaryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PullRequestSummaryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PullRequestSummaryResponse&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&const DeepCollectionEquality().equals(other._labels, _labels)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,number,title,author,draft,htmlUrl,const DeepCollectionEquality().hash(_labels),createdAt);

@override
String toString() {
  return 'PullRequestSummaryResponse(number: $number, title: $title, author: $author, draft: $draft, htmlUrl: $htmlUrl, labels: $labels, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PullRequestSummaryResponseCopyWith<$Res> implements $PullRequestSummaryResponseCopyWith<$Res> {
  factory _$PullRequestSummaryResponseCopyWith(_PullRequestSummaryResponse value, $Res Function(_PullRequestSummaryResponse) _then) = __$PullRequestSummaryResponseCopyWithImpl;
@override @useResult
$Res call({
 int number, String title, String author, bool draft, String htmlUrl, List<String> labels, DateTime createdAt
});




}
/// @nodoc
class __$PullRequestSummaryResponseCopyWithImpl<$Res>
    implements _$PullRequestSummaryResponseCopyWith<$Res> {
  __$PullRequestSummaryResponseCopyWithImpl(this._self, this._then);

  final _PullRequestSummaryResponse _self;
  final $Res Function(_PullRequestSummaryResponse) _then;

/// Create a copy of PullRequestSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? title = null,Object? author = null,Object? draft = null,Object? htmlUrl = null,Object? labels = null,Object? createdAt = null,}) {
  return _then(_PullRequestSummaryResponse(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as bool,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
