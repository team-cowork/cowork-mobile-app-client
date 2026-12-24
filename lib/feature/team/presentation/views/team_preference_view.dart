import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/edit_text_sheet.dart';
import '../../../../shared/widgets/settings_caption.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../../setting/data/preference_repository.dart';
import '../blocs/team_preference/team_preference_bloc.dart';

/// 팀 세부 설정 화면. 팀 설정의 `세부 설정` 에서 들어온다.
///
/// 태그 스팸 차단과 닉네임 형식 안내를 바꾼다. 바꿀 권한(`manage_team`)은 서버가
/// 검사하고, 거절하면 사유를 알린다.
class TeamPreferenceView extends StatelessWidget {
  const TeamPreferenceView({required this.teamId, super.key});

  final int teamId;

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<TeamPreferenceBloc, TeamPreferenceData>(
      create: (context) => TeamPreferenceBloc(
        teamId: teamId,
        preferenceRepository: context.read<PreferenceRepository>(),
      )..add(const TeamPreferenceEvent.requested()),
      errorTitle: '세부 설정을 불러오지 못했어요',
      onRetry: (context) => context.read<TeamPreferenceBloc>().add(
        const TeamPreferenceEvent.requested(),
      ),
      builder: (context, data) {
        final bloc = context.read<TeamPreferenceBloc>();
        final preference = data.preference;
        final example = preference.nicknameFormatExample;

        return BlocListener<TeamPreferenceBloc, TeamPreferenceState>(
          listenWhen: (previous, current) =>
              current is AsyncSuccess<TeamPreferenceData> &&
              current.data.errorMessage != null,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  (state as AsyncSuccess<TeamPreferenceData>)
                      .data
                      .errorMessage!,
                ),
              ),
            ),
          child: SafeArea(
            child: Column(
              children: [
                SettingsHeader(title: '세부 설정', onBack: () => context.pop()),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s8,
                      AppSpacing.s16,
                      AppSpacing.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 20,
                      children: [
                        SettingsCaption(
                          description:
                              '켜면 소유자·관리자가 아닌 멤버가 메시지 하나에 너무 많은 사람을 '
                              '멘션하거나, 짧은 시간에 멘션을 몰아 보내면 전송을 막아요.',
                          child: SettingsSection(
                            title: '멘션',
                            children: [
                              SettingsTile(
                                label: '태그 스팸 차단',
                                trailing: CoworkSwitch(
                                  value: preference.tagSpamBlock,
                                  semanticLabel: '태그 스팸 차단',
                                  onChanged: (v) => bloc.add(
                                    TeamPreferenceEvent.tagSpamBlockToggled(v),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SettingsCaption(
                          description:
                              '켜면 팀에 들어올 때 예시를 보여 주고 팀 닉네임을 정하도록 안내해요. '
                              '형식을 검사하지는 않아요.',
                          child: SettingsSection(
                            title: '닉네임',
                            children: [
                              SettingsTile(
                                label: '닉네임 형식 안내',
                                trailing: CoworkSwitch(
                                  value: preference.nicknameFormatEnforced,
                                  semanticLabel: '닉네임 형식 안내',
                                  onChanged: (v) => _toggleNicknameFormat(
                                    context,
                                    v,
                                    example,
                                  ),
                                ),
                              ),
                              SettingsTile(
                                label: '형식 예시',
                                trailing: SettingsTrailingValue(
                                  value: example ?? '없음',
                                ),
                                onTap: () async {
                                  final text = await _editExample(
                                    context,
                                    example,
                                  );
                                  if (text != null && !bloc.isClosed) {
                                    bloc.add(
                                      TeamPreferenceEvent.nicknameExampleChanged(
                                        text,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 안내를 켜려면 예시가 있어야 한다(서버가 예시 없이 켜는 것을 거절한다). 예시가
  /// 없으면 먼저 받아 함께 보낸다. 받지 못하면 켜지 않는다.
  static Future<void> _toggleNicknameFormat(
    BuildContext context,
    bool enabled,
    String? example,
  ) async {
    final bloc = context.read<TeamPreferenceBloc>();
    if (!enabled || example != null) {
      bloc.add(TeamPreferenceEvent.nicknameFormatToggled(enabled));
      return;
    }
    final text = await _editExample(context, null);
    if (text == null || bloc.isClosed) return;
    bloc.add(TeamPreferenceEvent.nicknameFormatToggled(true, example: text));
  }

  static Future<String?> _editExample(BuildContext context, String? example) =>
      EditTextSheet.show(
        context,
        title: '닉네임 형식 예시 (예: 홍길동/백엔드)',
        initialText: example ?? '',
        allowEmpty: false,
        singleLine: true,
      );
}
