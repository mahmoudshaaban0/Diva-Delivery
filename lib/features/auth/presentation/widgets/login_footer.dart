import 'package:diva_driver/core/design_system/atoms/app_filled_button.dart';
import 'package:diva_driver/core/design_system/atoms/app_text.dart';
import 'package:diva_driver/core/design_system/tokens/app_insets.dart';
import 'package:diva_driver/core/design_system/tokens/app_spacing.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/auth/presentation/widgets/login_privacy_notice.dart';
import 'package:flutter/material.dart';

/// Primary action + privacy notice pinned to the bottom (Figma "Footer").
class LoginFooter extends StatelessWidget {
  const LoginFooter({
    required this.label,
    required this.isLoading,
    required this.onPressed,
    required this.onPrivacyPolicy,
    super.key,
  });

  /// Toast bottom margin that clears this footer: 12 + 46 button + 4 +
  /// 36 privacy line (8 padding around it), plus the 16 gap from the design.
  static const double toastClearance = 114;

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;
  final VoidCallback onPrivacyPolicy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppInsets.only(start: 20, end: 20, top: 12),
      child: Column(
        children: [
          AppFilledButton(
            isLoading: isLoading,
            onPressed: onPressed,
            child: AppText(
              label,
              style: context.typography.subtitleM.copyWith(
                fontWeight: FontWeight.w700,
              ),
              color: context.colors.buttonPrimary.label,
            ),
          ),
          gapH4,
          LoginPrivacyNotice(onTap: onPrivacyPolicy),
        ],
      ),
    );
  }
}
