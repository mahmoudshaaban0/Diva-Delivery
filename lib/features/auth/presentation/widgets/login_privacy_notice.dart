import 'package:diva_driver/core/design_system/tokens/app_insets.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

/// "By continuing you agree to the Privacy Policy". The whole line opens the
/// policy, so the touch target is bigger than the underlined words.
class LoginPrivacyNotice extends StatelessWidget {
  const LoginPrivacyNotice({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text.rich(
            TextSpan(
              text: '${context.localizations.privacyNotice} ',
              children: [
                TextSpan(
                  text: context.localizations.privacyPolicy,
                  style: TextStyle(
                    color: context.colors.brandPrimary,
                    decoration: TextDecoration.underline,
                    decorationColor: context.colors.brandPrimary,
                  ),
                ),
              ],
            ),
            style: context.typography.bodyXS.copyWith(
              color: context.colors.textCaption,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
