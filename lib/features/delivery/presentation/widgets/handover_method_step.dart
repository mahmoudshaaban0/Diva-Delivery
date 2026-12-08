import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_due_card.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_option_card.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 05 "طريقة الدفع": the amount due and how the customer paid
/// (cash or bank transfer).
class HandoverMethodStep extends StatelessWidget {
  const HandoverMethodStep({
    required this.order,
    required this.method,
    required this.onSelect,
    super.key,
  });

  final OrderModel order;
  final PaymentMethod method;
  final ValueChanged<PaymentMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20.h,
      children: [
        HandoverDueCard(
          order: order,
          label: context.localizations.handoverDueCollect,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8.h,
          children: [
            AppText(
              context.localizations.handoverHowPaid,
              style: context.typography.subtitleM,
            ),
            HandoverOptionCard(
              title: context.localizations.handoverCash,
              description: context.localizations.handoverCashHint,
              iconAsset: Assets.vectorsIcMoney22,
              selected: method == PaymentMethod.cashOnDelivery,
              onTap: () => onSelect(PaymentMethod.cashOnDelivery),
            ),
            HandoverOptionCard(
              title: context.localizations.paymentBankTransfer,
              description: context.localizations.handoverBankHint,
              iconAsset: Assets.vectorsIcBank22,
              selected: method == PaymentMethod.bankTransfer,
              onTap: () => onSelect(PaymentMethod.bankTransfer),
            ),
          ],
        ),
      ],
    );
  }
}
