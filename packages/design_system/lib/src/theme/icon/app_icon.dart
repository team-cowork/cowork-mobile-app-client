import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 앱 아이콘 모음
class AppIcon {
  AppIcon._();

  // 공통
  static const IconData home = Icons.home_outlined;
  static const IconData back = Icons.arrow_back_ios_new;
  static const IconData close = Icons.close;
  static const IconData settings = Icons.settings_outlined;


  // 네비게이션
  static const IconData navHome = Icons.home_outlined;
  static const IconData navProfile = Icons.person_outline;
  static const IconData navNotification = Icons.notifications_outlined;
  static const IconData navChannel = Icons.forum_outlined;
  static const IconData navIssue = Icons.view_kanban_outlined;
  static const IconData navNote = Icons.description_outlined;

  // 브랜드
  static Widget logo() => Image.asset(
    'assets/images/cowork_logo.png',
    package: 'cowork_design_system',
    fit: BoxFit.contain,
  );

  /// DataGSM 브랜드 `D` 마크. 로그인 버튼 라벨은 텍스트로 직접 그린다.
  static Widget dataGsm({double size = 20}) => Image.asset(
    'assets/images/datagsm_logo.png',
    package: 'cowork_design_system',
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );

  static Widget github({double size = 20, Color color = AppColors.ink}) =>
      SvgPicture.string(
        _githubMark,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        excludeFromSemantics: true,
      );

  static const _githubMark =
      '<svg viewBox="0 0 16 16" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.013 8.013 0 0016 8c0-4.42-3.58-8-8-8z"/></svg>';

  static Widget hashChannel({double size = AppSize.iconSmall}) => Image.asset(
    'assets/images/hash_channel.png',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
    color: AppColors.neutral300,
  );

  static Widget dropDown({double size = AppSize.iconSmall}) => SvgPicture.asset(
    'assets/images/chevron-down.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget bell({double size = AppSize.iconSmall}) => SvgPicture.asset(
    'assets/images/bell.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget chat({double size = AppSize.iconSmall}) => Image.asset(
    'assets/images/chat.png',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget speaker({double size = AppSize.iconSmall}) => Image.asset(
    'assets/images/speaker.png',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget channelChat({double size = AppSize.iconXSmall}) => Image.asset(
    'assets/images/channel_chat.png',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget webhook({double size = AppSize.iconSmall}) => Image.asset(
    'assets/images/webhook.png',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget plus({double size = AppSize.iconSmall}) => Image.asset(
    'assets/images/plus.png',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget taskAssigned({double size = AppSize.iconSmall}) => SvgPicture.asset(
    'assets/images/task_assigned.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget gitPush({double size = AppSize.iconSmall}) => SvgPicture.asset(
    'assets/images/git_push.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget clear({double size = AppSize.iconSmall}) => SvgPicture.asset(
    'assets/images/clear.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget users({double size = AppSize.iconMedium}) => SvgPicture.asset(
    'assets/images/users.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget more({double size = AppSize.iconMedium}) => SvgPicture.asset(
    'assets/images/more.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget userPlus({double size = AppSize.iconMedium}) =>
      SvgPicture.asset(
        'assets/images/user-plus.svg',
        package: 'cowork_design_system',
        width: size,
        height: size,
        fit: BoxFit.contain,
      );

  static Widget chevronBack({double size = AppSize.iconLarge}) =>
      SvgPicture.asset(
        'assets/images/chevron-back.svg',
        package: 'cowork_design_system',
        width: size,
        height: size,
        fit: BoxFit.contain,
      );

  static Widget hash({double size = AppSize.iconMedium}) => SvgPicture.asset(
    'assets/images/hash.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget send({double size = AppSize.iconSmall}) => SvgPicture.asset(
    'assets/images/send.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget attach({double size = AppSize.iconMedium}) =>
      SvgPicture.asset(
        'assets/images/attach.svg',
        package: 'cowork_design_system',
        width: size,
        height: size,
        fit: BoxFit.contain,
      );

  static Widget muted({double size = 14}) => SvgPicture.asset(
    'assets/images/muted.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget edit({double size = AppSize.iconMedium}) => SvgPicture.asset(
    'assets/images/edit.svg',
    package: 'cowork_design_system',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );

  static Widget dmHome({double size = AppSize.iconMedium}) =>
      SvgPicture.asset(
        'assets/images/dm-home.svg',
        package: 'cowork_design_system',
        width: size,
        height: size,
        fit: BoxFit.contain,
      );

  static Widget search({double size = AppSize.iconMedium}) =>
      SvgPicture.asset(
        'assets/images/search.svg',
        package: 'cowork_design_system',
        width: size,
        height: size,
        fit: BoxFit.contain,
      );

}
