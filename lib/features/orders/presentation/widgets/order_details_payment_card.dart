import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/atoms/app_tone_icon.dart';
import 'package:diva_driver/core/design_system/molecules/app_info_card.dart';
import 'package:diva_driver/core/design_system/molecules/app_info_row.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:flutter/material.dart';

/// "الدفع": method and status. Yellow while cash is still to collect
/// ("غير مدفوع"), green once paid ("مدفوع" / "تم التحصيل نقدًا").
class OrderDetailsPaymentCard extends StatelessWidget {
  const OrderDetailsPaymentCard({required this.order, super.key});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AppInfoCard(
      title: context.localizations.orderPayment,
      icon: AppToneIcon(
        iconAsset: Assets.vectorsIcWallet16,
        tone: order.isPaid ? AppTone.green : AppTone.yellow,
      ),
      rows: [
        AppInfoRow(
          label: context.localizations.paymentMethod,
          value: switch (order.paymentMethod) {
            PaymentMethod.cashOnDelivery =>
              context.localizations.paymentCashOnDelivery,
            PaymentMethod.bankTransfer =>
              context.localizations.paymentBankTransfer,
          },
        ),
        AppInfoRow(
          label: context.localizations.paymentStatus,
          value: !order.isPaid
              ? context.localizations.paymentUnpaid
              : order.paymentMethod == PaymentMethod.bankTransfer
              ? context.localizations.paymentPaid
              : context.localizations.paymentCollectedCash,
          valueColor: order.isPaid
              ? context.colors.systemGreenText
              : context.colors.systemYellowText,
        ),
      ],
    );
  }
}
