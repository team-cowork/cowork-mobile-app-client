import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/slash_command.dart';

/// 입력창 위에 보이는 슬래시 커맨드 추천. 입력이 `/` 로 시작하고 커맨드 이름을 쓰는
/// 동안만 보인다. 고르면 [controller] 에 커맨드 이름을 채워 제목을 이어 쓰게 한다.
class SlashCommandSuggestions extends StatelessWidget {
  const SlashCommandSuggestions({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final commands = SlashCommand.suggestionsFor(controller.text);
        if (commands.isEmpty) return const SizedBox.shrink();
        final colors = context.colors;

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadius.r14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final command in commands)
                _CommandRow(command: command, onTap: () => _fill(command)),
            ],
          ),
        );
      },
    );
  }

  void _fill(SlashCommand command) {
    final text = command.prefill;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({required this.command, required this.onTap});

  final SlashCommand command;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Icon(Icons.terminal, size: 18, color: colors.onSurfaceVariant),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s4,
                children: [
                  Text(
                    command.usage,
                    style: AppFont.labelS.copyWith(color: colors.onSurface),
                  ),
                  Text(
                    command.description,
                    style: AppFont.subtextS.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
