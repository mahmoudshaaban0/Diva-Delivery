import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_filled_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_icon_badge.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_price.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/formatters/ltr_formatter.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_next_order_card.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 05 "تم التسليم": success, what was collected, the next order
/// (when there is one) and "العودة للرئيسية".
class HandoverDoneView extends StatelessWidget {
  const HandoverDoneView({
    required this.order,
    required this.isBankTransfer,
    required this.onHome,
    required this.onNavigateNext,
    required this.onCallNext,
    this.collectedAmount,
    this.nextOrder,
    super.key,
  });

  final OrderModel order;
  final bool isBankTransfer;

  /// Null for prepaid orders.
  final double? collectedAmount;
  final OrderModel? nextOrder;
  final VoidCallback onHome;
  final ValueChanged<OrderModel> onNavigateNext;
  final ValueChanged<OrderModel> onCallNext;

  @override
  Widget build(BuildContext context) {
    final amount = collectedAmount;
    final next = nextOrder;

    return SingleChildScrollView(
      padding: AppInsets.symmetric(horizontal: 20, vertical: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20.h,
        children: [
          const Center(
            child: AppIconBadge(
              assetPath: Assets.vectorsIcTick26,
              tone: AppIconBadgeTone.success,
              size: AppIconBadgeSize.sheet,
            ),
          ),
          Column(
            spacing: 8.h,
            children: [
              AppText(
                context.localizations.handoverDoneTitle,
                style: context.typography.title2XS,
                textAlign: TextAlign.center,
              ),
              if (amount == null)
                AppText(
                  context.localizations.handoverDonePrepaid(
                    LtrFormatter.code(order.code),
                  ),
                  style: context.typography.bodyM,
                  color: context.colors.textSubTitle,
                  textAlign: TextAlign.center,
                )
              else
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4.w,
                  children: [
                    AppText(
                      context.localizations.handoverDoneCollected(
                        LtrFormatter.code(order.code),
                      ),
                      style: context.typography.bodyM,
                      color: context.colors.textSubTitle,
                    ),
                    AppPrice(
                      amount: amount,
                      showCents: true,
                      style: context.typography.subtitleM,
                    ),
                    AppText(
                      isBankTransfer
                          ? context.localizations.paymentBankTransfer
                          : context.localizations.handoverCash,
                      style: context.typography.bodyM,
                      color: context.colors.textSubTitle,
                    ),
                  ],
                ),
            ],
          ),
          if (next != null)
            HandoverNextOrderCard(
              order: next,
              onNavigate: () => onNavigateNext(next),
              onCall: () => onCallNext(next),
            ),
          AppFilledButton(
            variant: AppFilledVariant.primarySoft,
            onPressed: onHome,
            child: AppText(
              context.localizations.handoverBackHome,
              style: context.typography.subtitleM.copyWith(
                fontWeight: FontWeight.w700,
              ),
              color: context.colors.buttonPrimary.onSoft,
            ),
          ),
        ],
      ),
    );
  }
}
