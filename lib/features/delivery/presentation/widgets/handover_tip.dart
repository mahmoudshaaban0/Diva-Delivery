import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma "Tip": what to photograph, with a camera icon.
class HandoverTip extends StatelessWidget {
  const HandoverTip({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.brandPrimaryTint,
        borderRadius: AppRadius.r12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8.w,
        children: [
          AppSvgIcon(
            Assets.vectorsIcCamera18,
            size: 18,
            color: context.colors.textSubTitle,
          ),
          Expanded(
            child: AppText(
              message,
              style: context.typography.bodyS,
              color: context.colors.textSubTitle,
            ),
          ),
        ],
      ),
    );
  }
}
