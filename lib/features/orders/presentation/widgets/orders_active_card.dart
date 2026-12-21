import 'package:diva_driver/core/design_system/organisms/app_next_order_card.dart';
import 'package:diva_driver/core/formatters/address_formatter.dart';
import 'package:diva_driver/core/formatters/amount_formatter.dart';
import 'package:diva_driver/core/formatters/ltr_formatter.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:diva_driver/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:flutter/material.dart';

/// The order being delivered now, pinned above the list (Figma
/// `Courier/Next Order Card`): who, where, the cash to collect, and direct
/// actions ("متابعة الملاحة" · call).
class OrdersActiveCard extends StatelessWidget {
  const OrdersActiveCard({
    required this.order,
    required this.onNavigate,
    required this.onCall,
    this.onTap,
    this.kicker,
    this.showStatus = true,
    super.key,
  });

  final OrderModel order;

  /// Opens the order details.
  final VoidCallback? onTap;
  final VoidCallback onNavigate;
  final VoidCallback onCall;

  /// Defaults to "طلبك الحالي · قيد التوصيل".
  final String? kicker;

  /// The status chip at the end of the kicker row.
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final distance = order.distanceKm;

    return AppNextOrderCard(
      kicker: kicker ?? context.localizations.ordersActiveKicker,
      badge: showStatus
          ? OrderStatusChip(status: order.status, pulse: true)
          : null,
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
      onTap: onTap,
      onNavigate: onNavigate,
      onCall: onCall,
    );
  }
}
