import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_price.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 04 "Collect": the amount and how it's paid. Yellow "المطلوب
/// تحصيله" while cash is due; green "لا يوجد تحصيل" for a bank transfer or
/// cash already collected.
class DeliveryCollectCard extends StatelessWidget {
  const DeliveryCollectCard({required this.order, super.key});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final toCollect = order.needsCollection;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: toCollect
            ? context.colors.systemYellowBg
            : context.colors.systemGreenBg,
        borderRadius: AppRadius.r16,
        border: Border.all(
          color: toCollect
              ? context.colors.systemYellowStroke
              : context.colors.systemGreenStroke,
        ),
      ),
      child: Padding(
        padding: AppInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 8.w,
          children: [
            AppSvgIcon(
              Assets.vectorsIcWallet18,
              size: 18,
              color: toCollect
                  ? context.colors.systemYellowText
                  : context.colors.systemGreenText,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    toCollect
                        ? context.localizations.deliveryToCollect
                        : context.localizations.deliveryNothingToCollect,
                    style: context.typography.subtitleS,
                    color: context.colors.brandDeep,
                  ),
                  AppText(
                    switch (order.paymentMethod) {
                      PaymentMethod.cashOnDelivery =>
                        order.isPaid
                            ? context.localizations.paymentCollectedCash
                            : context.localizations.paymentCashOnDelivery,
                      PaymentMethod.bankTransfer =>
                        context.localizations.paymentBankTransfer,
                    },
                    style: context.typography.bodyXS,
                    color: context.colors.brandDeep,
                  ),
                ],
              ),
            ),
            AppPrice(
              amount: order.total,
              showCents: true,
              style: context.typography.title2XS,
              color: context.colors.brandDeep,
            ),
          ],
        ),
      ),
    );
  }
}
