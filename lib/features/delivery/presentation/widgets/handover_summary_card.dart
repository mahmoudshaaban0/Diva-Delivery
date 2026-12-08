import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/molecules/app_info_card.dart';
import 'package:limitless_code_template/core/design_system/molecules/app_info_row.dart';
import 'package:limitless_code_template/core/formatters/ltr_formatter.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma "ملخص التسليم": customer, order number, how it was paid and the
/// amount collected.
class HandoverSummaryCard extends StatelessWidget {
  const HandoverSummaryCard({
    required this.order,
    required this.isBankTransfer,
    this.collectedAmount,
    super.key,
  });

  final OrderModel order;
  final bool isBankTransfer;

  /// Null for prepaid orders (no amount row).
  final double? collectedAmount;

  @override
  Widget build(BuildContext context) {
    final amount = collectedAmount;

    return AppInfoCard(
      title: context.localizations.handoverSummary,
      rows: [
        AppInfoRow(
          label: context.localizations.handoverCustomer,
          value: order.customerName,
        ),
        AppInfoRow(
          label: context.localizations.orderNumber,
          value: LtrFormatter.code(order.code),
        ),
        AppInfoRow(
          label: context.localizations.paymentMethod,
          value: amount == null
              ? context.localizations.handoverPrepaid
              : isBankTransfer
              ? context.localizations.paymentBankTransfer
              : context.localizations.handoverCash,
        ),
        if (amount != null)
          AppInfoRow(
            label: context.localizations.handoverCollected,
            amount: amount,
          ),
      ],
    );
  }
}
