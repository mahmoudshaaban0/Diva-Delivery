import 'package:diva_driver/core/design_system/organisms/app_next_order_card.dart';
import 'package:diva_driver/core/formatters/address_formatter.dart';
import 'package:diva_driver/core/formatters/amount_formatter.dart';
import 'package:diva_driver/core/formatters/ltr_formatter.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:flutter/material.dart';

/// "طلبك التالي" on the "تم التسليم" screen (Figma
/// `Courier/Next Order Card`).
class HandoverNextOrderCard extends StatelessWidget {
  const HandoverNextOrderCard({
    required this.order,
    required this.onNavigate,
    required this.onCall,
    super.key,
  });

  final OrderModel order;
  final VoidCallback onNavigate;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final distance = order.distanceKm;

    return AppNextOrderCard(
      kicker: context.localizations.handoverNextOrder,
      title: order.customerName,
      meta: context.localizations.ordersActiveMeta(
        LtrFormatter.code(order.code),
        order.address.isNotEmpty
            ? AddressFormatter.compact(order.address)
            : order.district,
        distance == null
            ? ''
            : context.localizations.distanceKm(
                AmountFormatter.oneDecimal(distance),
              ),
      ),
      collectLabel: order.needsCollection
          ? context.localizations.ordersCollect
          : null,
      collectAmount: order.needsCollection ? order.total : null,
      navigateLabel: context.localizations.ordersContinueNavigation,
      callTooltip: context.localizations.callCustomer,
      onNavigate: onNavigate,
      onCall: onCall,
    );
  }
}
