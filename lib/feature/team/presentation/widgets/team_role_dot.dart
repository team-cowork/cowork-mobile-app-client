import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 역할 색상([colorHex], `#RRGGBB`)을 보이는 동그라미. 역할 목록·상세에서 쓴다.
class TeamRoleDot extends StatelessWidget {
  const TeamRoleDot({required this.colorHex, this.size = 12, super.key});

  final String colorHex;
  final double size;

  /// `#RRGGBB` 를 색으로. 읽을 수 없으면 회색.
  static Color colorOf(String colorHex) {
    final value = int.tryParse(colorHex.replaceFirst('#', ''), radix: 16);
    if (colorHex.length != 7 || value == null) return AppColors.neutral300;
    return Color(0xFF000000 | value);
  }

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: colorOf(colorHex), shape: BoxShape.circle),
  );
}
