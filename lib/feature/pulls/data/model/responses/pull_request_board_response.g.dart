// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pull_request_board_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PullRequestBoardResponse _$PullRequestBoardResponseFromJson(
  Map<String, dynamic> json,
) => _PullRequestBoardResponse(
  draft:
      (json['draft'] as List<dynamic>?)
          ?.map(
            (e) =>
                PullRequestSummaryResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  inReview:
      (json['inReview'] as List<dynamic>?)
          ?.map(
            (e) =>
                PullRequestSummaryResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$PullRequestBoardResponseToJson(
  _PullRequestBoardResponse instance,
) => <String, dynamic>{'draft': instance.draft, 'inReview': instance.inReview};
