import 'package:diva_driver/core/design_system/atoms/app_outlined_button.dart';
import 'package:diva_driver/core/design_system/atoms/app_text.dart';
import 'package:diva_driver/core/design_system/molecules/app_inline_alert.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

/// The "تعذّر التسليم" reasons couldn't be loaded: a red alert and a retry.
class DeliveryReasonsError extends StatelessWidget {
  const DeliveryReasonsError({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12.h,
      children: [
        AppInlineAlert(message: context.localizations.deliveryReasonsLoadError),
        AppOutlinedButton(
          onPressed: onRetry,
          child: AppText(context.localizations.retry),
        ),
      ],
    );
  }
}
