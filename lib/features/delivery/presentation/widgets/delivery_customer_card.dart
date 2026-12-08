import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_circle_icon_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/formatters/address_formatter.dart';
import 'package:limitless_code_template/core/formatters/name_formatter.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 04 "Customer": avatar, name and address, then "call" and
/// "message" (WhatsApp). Both are disabled while the server sends no
/// phone number.
class DeliveryCustomerCard extends StatelessWidget {
  const DeliveryCustomerCard({
    required this.order,
    required this.onCall,
    required this.onMessage,
    super.key,
  });

  final OrderModel order;
  final VoidCallback onCall;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final hasPhone = order.phone.isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.r20,
        border: Border.all(color: context.colors.surfaceStroke),
      ),
      child: Padding(
        padding: AppInsets.all(12),
        child: Row(
          spacing: 8.w,
          children: [
            Expanded(
              child: Row(
                spacing: 12.w,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: context.colors.brandPrimaryTint,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: AppText(
                      NameFormatter.initials(order.customerName),
                      style: context.typography.subtitleM,
                      color: context.colors.brandPrimary,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2.h,
                      children: [
                        AppText(
                          order.customerName,
                          style: context.typography.subtitleM,
                          color: context.colors.textTitle,
                          maxLines: 1,
                        ),
                        AppText(
                          order.address.isNotEmpty
                              ? AddressFormatter.compact(order.address)
                              : context.localizations.orderAddress(
                                  order.district,
                                  order.city,
                                ),
                          style: context.typography.bodyS,
                          color: context.colors.textSubTitle,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppCircleIconButton(
              variant: AppCircleIconButtonVariant.green,
              tooltip: context.localizations.callCustomer,
              onPressed: hasPhone ? onCall : null,
              icon: AppSvgIcon(
                Assets.vectorsIcCall22,
                size: 22,
                color: context.colors.systemGreenText,
              ),
            ),
            AppCircleIconButton(
              tooltip: context.localizations.messageCustomer,
              onPressed: hasPhone ? onMessage : null,
              icon: AppSvgIcon(
                Assets.vectorsIcBubbleChat22,
                size: 22,
                color: context.colors.textTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
