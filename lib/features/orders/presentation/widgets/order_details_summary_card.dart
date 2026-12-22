import 'package:diva_driver/core/design_system/atoms/app_price.dart';
import 'package:diva_driver/core/design_system/atoms/app_text.dart';
import 'package:diva_driver/core/design_system/molecules/app_info_card.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/orders/data/models/order_details_model.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:flutter/material.dart';

/// Order summary (no title): the total (it already includes delivery and
/// any discount), labelled "الإجمالي المطلوب تحصيله" while cash is due,
/// "المبلغ المحصّل" once collected (`payment_proof.collected_amount`, or
/// the total when the server doesn't send it), or "الإجمالي" for a bank
/// transfer.
class OrderDetailsSummaryCard extends StatelessWidget {
  const OrderDetailsSummaryCard({required this.details, super.key});

  final OrderDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final order = details.order;

    return AppInfoCard(
      rows: [
        Row(
          children: [
            Expanded(
              child: AppText(
                order.needsCollection
                    ? context.localizations.totalToCollect
                    : order.paymentMethod == PaymentMethod.cashOnDelivery
                    ? context.localizations.totalCollected
                    : context.localizations.orderTotal,
                style: context.typography.subtitleS,
                color: context.colors.textTitle,
              ),
            ),
            AppPrice(
              amount:
                  !order.needsCollection &&
                      order.paymentMethod == PaymentMethod.cashOnDelivery
                  ? details.collectedAmount ?? order.total
                  : order.total,
              showCents: true,
              style: context.typography.title3XS,
              color: context.colors.brandPrimary,
            ),
          ],
        ),
      ],
    );
  }
}
