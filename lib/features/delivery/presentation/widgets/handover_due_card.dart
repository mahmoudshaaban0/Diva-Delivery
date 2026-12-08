import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_price.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/formatters/ltr_formatter.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma "Due Card": the amount to collect (or to transfer) with the order
/// code and customer.
class HandoverDueCard extends StatelessWidget {
  const HandoverDueCard({required this.order, required this.label, super.key});

  final OrderModel order;

  /// "المطلوب تحصيله" / "المطلوب تحويله".
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.brandPrimaryTint,
        borderRadius: AppRadius.r20,
        border: Border.all(color: context.colors.brandPrimary200),
      ),
      child: Row(
        spacing: 12.w,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2.h,
              children: [
                AppText(
                  label,
                  style: context.typography.subtitleS,
                  color: context.colors.textSubTitle,
                ),
                AppText(
                  context.localizations.handoverDueMeta(
                    LtrFormatter.code(order.code),
                    order.customerName,
                  ),
                  style: context.typography.bodyXS,
                  color: context.colors.textCaption,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          AppPrice(
            amount: order.total,
            showCents: true,
            style: context.typography.title2XS,
          ),
        ],
      ),
    );
  }
}
