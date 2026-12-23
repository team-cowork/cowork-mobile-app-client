// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_file_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelFileResponse {

/// 지울 때(`DELETE /files/{fileId}`) 쓰는 id.
 String get fileId;/// 파일이 붙은 메시지. 받을 주소는 이 메시지와 [attachmentIndex] 로 받는다.
 String get messageId;/// 메시지 안에서 몇 번째 첨부인지.
 int get attachmentIndex; String get fileName;/// 바이트 단위.
 int get fileSize; String get mimeType;/// 스포일러로 가린 파일인지.
 bool get spoiler; int get uploaderId;/// 서버가 찾지 못하면 올린 사람 id 를 글자로 준다.
 String get uploaderName; DateTime get uploadedAt;
/// Create a copy of ChannelFileResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelFileResponseCopyWith<ChannelFileResponse> get copyWith => _$ChannelFileResponseCopyWithImpl<ChannelFileResponse>(this as ChannelFileResponse, _$identity);

  /// Serializes this ChannelFileResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelFileResponse&&(identical(other.fileId, fileId) || other.fileId == fileId)&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.attachmentIndex, attachmentIndex) || other.attachmentIndex == attachmentIndex)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.fileSize, fileSize) || other.fileSize == fileSize)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.spoiler, spoiler) || other.spoiler == spoiler)&&(identical(other.uploaderId, uploaderId) || other.uploaderId == uploaderId)&&(identical(other.uploaderName, uploaderName) || other.uploaderName == uploaderName)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fileId,messageId,attachmentIndex,fileName,fileSize,mimeType,spoiler,uploaderId,uploaderName,uploadedAt);

@override
String toString() {
  return 'ChannelFileResponse(fileId: $fileId, messageId: $messageId, attachmentIndex: $attachmentIndex, fileName: $fileName, fileSize: $fileSize, mimeType: $mimeType, spoiler: $spoiler, uploaderId: $uploaderId, uploaderName: $uploaderName, uploadedAt: $uploadedAt)';
}


}

/// @nodoc
abstract mixin class $ChannelFileResponseCopyWith<$Res>  {
  factory $ChannelFileResponseCopyWith(ChannelFileResponse value, $Res Function(ChannelFileResponse) _then) = _$ChannelFileResponseCopyWithImpl;
@useResult
$Res call({
 String fileId, String messageId, int attachmentIndex, String fileName, int fileSize, String mimeType, bool spoiler, int uploaderId, String uploaderName, DateTime uploadedAt
});




}
/// @nodoc
class _$ChannelFileResponseCopyWithImpl<$Res>
    implements $ChannelFileResponseCopyWith<$Res> {
  _$ChannelFileResponseCopyWithImpl(this._self, this._then);

  final ChannelFileResponse _self;
  final $Res Function(ChannelFileResponse) _then;

/// Create a copy of ChannelFileResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileId = null,Object? messageId = null,Object? attachmentIndex = null,Object? fileName = null,Object? fileSize = null,Object? mimeType = null,Object? spoiler = null,Object? uploaderId = null,Object? uploaderName = null,Object? uploadedAt = null,}) {
  return _then(_self.copyWith(
fileId: null == fileId ? _self.fileId : fileId // ignore: cast_nullable_to_non_nullable
as String,messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,attachmentIndex: null == attachmentIndex ? _self.attachmentIndex : attachmentIndex // ignore: cast_nullable_to_non_nullable
as int,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,fileSize: null == fileSize ? _self.fileSize : fileSize // ignore: cast_nullable_to_non_nullable
as int,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,spoiler: null == spoiler ? _self.spoiler : spoiler // ignore: cast_nullable_to_non_nullable
as bool,uploaderId: null == uploaderId ? _self.uploaderId : uploaderId // ignore: cast_nullable_to_non_nullable
as int,uploaderName: null == uploaderName ? _self.uploaderName : uploaderName // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ChannelFileResponse].
extension ChannelFileResponsePatterns on ChannelFileResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChannelFileResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChannelFileResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChannelFileResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChannelFileResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChannelFileResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChannelFileResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileId,  String messageId,  int attachmentIndex,  String fileName,  int fileSize,  String mimeType,  bool spoiler,  int uploaderId,  String uploaderName,  DateTime uploadedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChannelFileResponse() when $default != null:
return $default(_that.fileId,_that.messageId,_that.attachmentIndex,_that.fileName,_that.fileSize,_that.mimeType,_that.spoiler,_that.uploaderId,_that.uploaderName,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileId,  String messageId,  int attachmentIndex,  String fileName,  int fileSize,  String mimeType,  bool spoiler,  int uploaderId,  String uploaderName,  DateTime uploadedAt)  $default,) {final _that = this;
switch (_that) {
case _ChannelFileResponse():
return $default(_that.fileId,_that.messageId,_that.attachmentIndex,_that.fileName,_that.fileSize,_that.mimeType,_that.spoiler,_that.uploaderId,_that.uploaderName,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileId,  String messageId,  int attachmentIndex,  String fileName,  int fileSize,  String mimeType,  bool spoiler,  int uploaderId,  String uploaderName,  DateTime uploadedAt)?  $default,) {final _that = this;
switch (_that) {
case _ChannelFileResponse() when $default != null:
return $default(_that.fileId,_that.messageId,_that.attachmentIndex,_that.fileName,_that.fileSize,_that.mimeType,_that.spoiler,_that.uploaderId,_that.uploaderName,_that.uploadedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(checked: true)
class _ChannelFileResponse implements ChannelFileResponse {
  const _ChannelFileResponse({required this.fileId, required this.messageId, required this.attachmentIndex, this.fileName = '', this.fileSize = 0, this.mimeType = '', this.spoiler = false, required this.uploaderId, this.uploaderName = '', required this.uploadedAt});
  factory _ChannelFileResponse.fromJson(Map<String, dynamic> json) => _$ChannelFileResponseFromJson(json);

/// 지울 때(`DELETE /files/{fileId}`) 쓰는 id.
@override final  String fileId;
/// 파일이 붙은 메시지. 받을 주소는 이 메시지와 [attachmentIndex] 로 받는다.
@override final  String messageId;
/// 메시지 안에서 몇 번째 첨부인지.
@override final  int attachmentIndex;
@override@JsonKey() final  String fileName;
/// 바이트 단위.
@override@JsonKey() final  int fileSize;
@override@JsonKey() final  String mimeType;
/// 스포일러로 가린 파일인지.
@override@JsonKey() final  bool spoiler;
@override final  int uploaderId;
/// 서버가 찾지 못하면 올린 사람 id 를 글자로 준다.
@override@JsonKey() final  String uploaderName;
@override final  DateTime uploadedAt;

/// Create a copy of ChannelFileResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelFileResponseCopyWith<_ChannelFileResponse> get copyWith => __$ChannelFileResponseCopyWithImpl<_ChannelFileResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChannelFileResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelFileResponse&&(identical(other.fileId, fileId) || other.fileId == fileId)&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.attachmentIndex, attachmentIndex) || other.attachmentIndex == attachmentIndex)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.fileSize, fileSize) || other.fileSize == fileSize)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.spoiler, spoiler) || other.spoiler == spoiler)&&(identical(other.uploaderId, uploaderId) || other.uploaderId == uploaderId)&&(identical(other.uploaderName, uploaderName) || other.uploaderName == uploaderName)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fileId,messageId,attachmentIndex,fileName,fileSize,mimeType,spoiler,uploaderId,uploaderName,uploadedAt);

@override
String toString() {
  return 'ChannelFileResponse(fileId: $fileId, messageId: $messageId, attachmentIndex: $attachmentIndex, fileName: $fileName, fileSize: $fileSize, mimeType: $mimeType, spoiler: $spoiler, uploaderId: $uploaderId, uploaderName: $uploaderName, uploadedAt: $uploadedAt)';
}


}

/// @nodoc
abstract mixin class _$ChannelFileResponseCopyWith<$Res> implements $ChannelFileResponseCopyWith<$Res> {
  factory _$ChannelFileResponseCopyWith(_ChannelFileResponse value, $Res Function(_ChannelFileResponse) _then) = __$ChannelFileResponseCopyWithImpl;
@override @useResult
$Res call({
 String fileId, String messageId, int attachmentIndex, String fileName, int fileSize, String mimeType, bool spoiler, int uploaderId, String uploaderName, DateTime uploadedAt
});




}
/// @nodoc
class __$ChannelFileResponseCopyWithImpl<$Res>
    implements _$ChannelFileResponseCopyWith<$Res> {
  __$ChannelFileResponseCopyWithImpl(this._self, this._then);

  final _ChannelFileResponse _self;
  final $Res Function(_ChannelFileResponse) _then;

/// Create a copy of ChannelFileResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileId = null,Object? messageId = null,Object? attachmentIndex = null,Object? fileName = null,Object? fileSize = null,Object? mimeType = null,Object? spoiler = null,Object? uploaderId = null,Object? uploaderName = null,Object? uploadedAt = null,}) {
  return _then(_ChannelFileResponse(
fileId: null == fileId ? _self.fileId : fileId // ignore: cast_nullable_to_non_nullable
as String,messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,attachmentIndex: null == attachmentIndex ? _self.attachmentIndex : attachmentIndex // ignore: cast_nullable_to_non_nullable
as int,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,fileSize: null == fileSize ? _self.fileSize : fileSize // ignore: cast_nullable_to_non_nullable
as int,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,spoiler: null == spoiler ? _self.spoiler : spoiler // ignore: cast_nullable_to_non_nullable
as bool,uploaderId: null == uploaderId ? _self.uploaderId : uploaderId // ignore: cast_nullable_to_non_nullable
as int,uploaderName: null == uploaderName ? _self.uploaderName : uploaderName // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
