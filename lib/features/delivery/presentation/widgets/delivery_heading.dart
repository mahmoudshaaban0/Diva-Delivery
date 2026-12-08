import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/formatters/amount_formatter.dart';
import 'package:limitless_code_template/core/formatters/date_formatter.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';
import 'package:limitless_code_template/features/orders/presentation/widgets/order_status_chip.dart';

/// Figma Flow 04 "Status Row": a small kicker and a big title at the start,
/// the status chip at the end.
///
/// - مع الكابتن: "طلب جاهز للتوصيل" + the distance (or "توجّه إلى العميل").
/// - في الطريق: "في الطريق إلى العميل" + the distance (or "تابع الملاحة").
/// - تم الوصول: "وصلت لموقع العميل · 11:32 ص" + "سلّم الطلب للعميل".
///
/// The distance needs the customer's coordinates from the server.
class DeliveryHeading extends StatelessWidget {
  const DeliveryHeading({
    required this.order,
    this.distanceMeters,
    this.arrivedAt,
    super.key,
  });

  final OrderModel order;
  final double? distanceMeters;
  final DateTime? arrivedAt;

  @override
  Widget build(BuildContext context) {
    final distance = distanceMeters;
    final arrived = arrivedAt;
    final distanceText = distance == null
        ? null
        : distance < 1000
        ? context.localizations.distanceMeters(
            AmountFormatter.format(distance.round()),
          )
        : context.localizations.distanceKm(
            AmountFormatter.oneDecimal(distance / 1000),
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.w,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4.h,
            children: [
              AppText(
                switch (order.status) {
                  OrderStatus.arrived =>
                    arrived == null
                        ? context.localizations.deliveryKickerArrived
                        : context.localizations.deliveryKickerArrivedAt(
                            DateFormatter.formatTime(arrived),
                          ),
                  OrderStatus.onTheWay =>
                    context.localizations.deliveryKickerOnTheWay,
                  _ => context.localizations.deliveryKickerReady,
                },
                style: context.typography.bodyS,
                color: context.colors.textSubTitle,
              ),
              AppText(
                switch (order.status) {
                  OrderStatus.arrived =>
                    context.localizations.deliveryTitleArrived,
                  OrderStatus.onTheWay =>
                    distanceText ?? context.localizations.deliveryTitleOnTheWay,
                  _ => distanceText ?? context.localizations.deliveryTitleReady,
                },
                style: context.typography.titleM,
                color: context.colors.textTitle,
              ),
            ],
          ),
        ),
        OrderStatusChip(
          status: order.status,
          pulse: order.status == OrderStatus.onTheWay,
        ),
      ],
    );
  }
}
