import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/settings_caption.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../../setting/data/channel_preference.dart';
import '../../../setting/data/preference_repository.dart';
import '../../data/repositories/channel_repository.dart';
import '../blocs/channel_preference/channel_preference_bloc.dart';

/// 채널 세부 설정 화면. 채널 설정의 `세부 설정` 에서 들어온다.
///
/// 텍스트 채널은 슬로우 모드를, 음성 채널은 비트레이트와 최대 인원을 바꾼다. 값은
/// 시트에서 골라 바꾼다. 바꿀 권한(`channel_manage`)과 값의 범위는 서버가 검사하고,
/// 거절하면 사유를 알린다.
class ChannelPreferenceView extends StatelessWidget {
  const ChannelPreferenceView({required this.channelId, super.key});

  final int channelId;

  /// 슬로우 모드 간격 보기(초). 0 은 끔.
  static const slowmodeOptions = [
    0,
    5,
    10,
    15,
    30,
    60,
    120,
    300,
    600,
    900,
    1800,
    3600,
    7200,
    21600,
  ];

  /// 비트레이트 보기(bps).
  static const bitrateOptions = [8000, 16000, 32000, 64000, 96000, 128000];

  /// 최대 인원 보기. 0 은 제한 없음.
  static const maxParticipantsOptions = [0, 2, 5, 10, 15, 20, 25, 50, 99];

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<ChannelPreferenceBloc, ChannelPreferenceData>(
      create: (context) => ChannelPreferenceBloc(
        channelId: channelId,
        channelRepository: context.read<ChannelRepository>(),
        preferenceRepository: context.read<PreferenceRepository>(),
      )..add(const ChannelPreferenceEvent.requested()),
      errorTitle: '세부 설정을 불러오지 못했어요',
      onRetry: (context) => context.read<ChannelPreferenceBloc>().add(
        const ChannelPreferenceEvent.requested(),
      ),
      builder: (context, data) {
        return BlocListener<ChannelPreferenceBloc, ChannelPreferenceState>(
          listenWhen: (previous, current) =>
              current is AsyncSuccess<ChannelPreferenceData> &&
              current.data.errorMessage != null,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  (state as AsyncSuccess<ChannelPreferenceData>)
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
                    child: switch ((data.text, data.voice)) {
                      (final text?, _) => _textSection(context, text),
                      (_, final voice?) => _voiceSection(context, voice),
                      _ => const SizedBox.shrink(),
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _textSection(BuildContext context, TextChannelPreference text) {
    final bloc = context.read<ChannelPreferenceBloc>();
    return SettingsCaption(
      description:
          '켜면 멤버마다 메시지를 보낸 뒤 정한 시간이 지나야 다시 보낼 수 있어요. '
          '슬로우 모드 무시 권한이 있으면 적용되지 않아요.',
      child: SettingsSection(
        title: '메시지',
        children: [
          SettingsTile(
            label: '슬로우 모드',
            trailing: SettingsTrailingValue(
              value: slowmodeLabel(text.slowmodeSeconds),
            ),
            onTap: () async {
              final seconds = await _OptionSheet.show(
                context,
                title: '슬로우 모드',
                options: slowmodeOptions,
                selected: text.slowmodeSeconds,
                labelOf: slowmodeLabel,
              );
              if (seconds != null && !bloc.isClosed) {
                bloc.add(ChannelPreferenceEvent.slowmodeChanged(seconds));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _voiceSection(BuildContext context, VoiceChannelPreference voice) {
    final bloc = context.read<ChannelPreferenceBloc>();
    return SettingsCaption(
      description: '비트레이트가 높을수록 음질이 좋지만 데이터를 더 써요.',
      child: SettingsSection(
        title: '음성',
        children: [
          SettingsTile(
            label: '비트레이트',
            trailing: SettingsTrailingValue(
              value: voice.bitrate == null
                  ? '기본'
                  : bitrateLabel(voice.bitrate!),
            ),
            onTap: () async {
              final bitrate = await _OptionSheet.show(
                context,
                title: '비트레이트',
                options: bitrateOptions,
                selected: voice.bitrate,
                labelOf: bitrateLabel,
              );
              if (bitrate != null && !bloc.isClosed) {
                bloc.add(ChannelPreferenceEvent.bitrateChanged(bitrate));
              }
            },
          ),
          SettingsTile(
            label: '최대 인원',
            trailing: SettingsTrailingValue(
              value: maxParticipantsLabel(voice.maxParticipants),
            ),
            onTap: () async {
              final count = await _OptionSheet.show(
                context,
                title: '최대 인원',
                options: maxParticipantsOptions,
                selected: voice.maxParticipants,
                labelOf: maxParticipantsLabel,
              );
              if (count != null && !bloc.isClosed) {
                bloc.add(ChannelPreferenceEvent.maxParticipantsChanged(count));
              }
            },
          ),
        ],
      ),
    );
  }

  /// 슬로우 모드 간격을 `끔`, `30초`, `1분 30초`, `6시간` 처럼 보인다. 다른 기기에서
  /// 보기에 없는 값으로 정했어도 그대로 읽히게 시·분·초로 나눈다.
  static String slowmodeLabel(int seconds) {
    if (seconds <= 0) return '끔';
    final hours = seconds ~/ 3600;
    final minutes = seconds % 3600 ~/ 60;
    final rest = seconds % 60;
    return [
      if (hours > 0) '$hours시간',
      if (minutes > 0) '$minutes분',
      if (rest > 0) '$rest초',
    ].join(' ');
  }

  /// 비트레이트를 `64kbps` 처럼 보인다. 1000 으로 나눠떨어지지 않으면 bps 로 보인다.
  static String bitrateLabel(int bitrate) =>
      bitrate % 1000 == 0 ? '${bitrate ~/ 1000}kbps' : '${bitrate}bps';

  static String maxParticipantsLabel(int count) =>
      count <= 0 ? '제한 없음' : '$count명';
}

/// 보기 중 하나를 고르는 시트. 고른 값을 돌려주고, 그냥 닫으면 null.
class _OptionSheet extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.labelOf,
  });

  final String title;
  final List<int> options;
  final int? selected;
  final String Function(int value) labelOf;

  static Future<int?> show(
    BuildContext context, {
    required String title,
    required List<int> options,
    required int? selected,
    required String Function(int value) labelOf,
  }) => showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.neutral800,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _OptionSheet(
      title: title,
      options: options,
      selected: selected,
      labelOf: labelOf,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s16,
            AppSpacing.s20,
            AppSpacing.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Text(
                  title,
                  style: AppFont.labelM.copyWith(
                    color: AppColors.darkOnSurface,
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final value in options)
                      InkWell(
                        onTap: () => Navigator.of(context).pop(value),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  labelOf(value),
                                  style: AppFont.subtextL.copyWith(
                                    color: AppColors.darkOnSurface,
                                  ),
                                ),
                              ),
                              if (value == selected)
                                const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: AppColors.red400,
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
