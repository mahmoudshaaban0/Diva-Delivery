import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma "Notice": the yellow hint shown when the cash differs from the
/// total.
class HandoverNotice extends StatelessWidget {
  const HandoverNotice({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.systemYellowBg,
        borderRadius: AppRadius.r12,
      ),
      child: Row(
        spacing: 8.w,
        children: [
          AppSvgIcon(
            Assets.vectorsIcInformationCircle18,
            size: 18,
            color: context.colors.systemYellowText,
          ),
          Expanded(
            child: AppText(
              message,
              style: context.typography.bodyS,
              color: context.colors.systemYellowText,
            ),
          ),
        ],
      ),
    );
  }
}
