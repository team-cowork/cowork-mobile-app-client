import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_team_ownership_request.freezed.dart';
part 'transfer_team_ownership_request.g.dart';

/// `PUT /teams/{teamId}/ownership` 요청 본문. 소유권을 받을 팀 멤버의 사용자 id.
@Freezed(fromJson: false, toJson: true)
abstract class TransferTeamOwnershipRequest
    with _$TransferTeamOwnershipRequest {
  const factory TransferTeamOwnershipRequest({required int targetUserId}) =
      _TransferTeamOwnershipRequest;
}
