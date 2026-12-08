import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_icon_badge.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_status_sheet.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma Flow 05 camera denied: "نحتاج الوصول للكاميرا" with "فتح
/// الإعدادات" / "ليس الآن".
class HandoverCameraSheet extends StatelessWidget {
  const HandoverCameraSheet({required this.onOpenSettings, super.key});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return AppStatusSheet(
      iconAsset: Assets.vectorsIcCamera22,
      tone: AppIconBadgeTone.warning,
      title: context.localizations.handoverCameraTitle,
      subtitle: context.localizations.handoverCameraText,
      primaryLabel: context.localizations.openSettings,
      onPrimary: onOpenSettings,
      secondaryLabel: context.localizations.handoverNotNow,
      onSecondary: () => Navigator.of(context).pop(),
    );
  }
}
