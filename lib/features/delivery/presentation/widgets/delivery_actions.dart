import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_filled_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_outlined_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/molecules/app_swipe_button.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 04 "Actions" for the order's [status]:
///
/// - مع الكابتن: "ابدأ الملاحة" (sets في الطريق and opens the maps app).
/// - في الطريق: swipe "اسحب لتأكيد الوصول" + "متابعة الملاحة".
/// - تم الوصول: "تم التسليم" + "تعذّر التسليم".
///
/// [pendingStatus] is the step being sent: its button shows a spinner and
/// the others wait.
class DeliveryActions extends StatelessWidget {
  const DeliveryActions({
    required this.status,
    required this.onStart,
    required this.onArrived,
    required this.onNavigate,
    required this.onDelivered,
    required this.onFailed,
    this.pendingStatus,
    super.key,
  });

  final OrderStatus status;
  final OrderStatus? pendingStatus;
  final VoidCallback onStart;
  final VoidCallback onArrived;
  final VoidCallback onNavigate;
  final VoidCallback onDelivered;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) {
    final busy = pendingStatus != null;
    final label = context.typography.subtitleM.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.h,
      children: switch (status) {
        OrderStatus.withCourier => [
          AppFilledButton(
            isLoading: pendingStatus == OrderStatus.onTheWay,
            onPressed: onStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4.w,
              children: [
                AppSvgIcon(
                  Assets.vectorsIcNavigation22,
                  size: 22,
                  color: context.colors.buttonPrimary.label,
                ),
                AppText(
                  context.localizations.deliveryStartNavigation,
                  style: label,
                  color: context.colors.buttonPrimary.label,
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4.w,
            children: [
              AppSvgIcon(
                Assets.vectorsIcLocation16,
                size: 16,
                color: context.colors.systemBlue,
              ),
              Flexible(
                child: AppText(
                  context.localizations.deliveryStartHint,
                  style: context.typography.bodyXS,
                  color: context.colors.textCaption,
                ),
              ),
            ],
          ),
        ],
        OrderStatus.onTheWay => [
          AppSwipeButton(
            label: context.localizations.deliverySwipeToArrive,
            state: pendingStatus == OrderStatus.arrived
                ? AppSwipeButtonState.checking
                : AppSwipeButtonState.idle,
            onSwiped: onArrived,
          ),
          AppFilledButton(
            variant: AppFilledVariant.primarySoft,
            onPressed: onNavigate,
            child: AppText(
              context.localizations.deliveryContinueNavigation,
              style: label,
              color: context.colors.buttonPrimary.onSoft,
            ),
          ),
        ],
        OrderStatus.arrived => [
          AppFilledButton(
            onPressed: busy ? null : onDelivered,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4.w,
              children: [
                AppSvgIcon(
                  Assets.vectorsIcTick22,
                  size: 22,
                  color: context.colors.buttonPrimary.label,
                ),
                AppText(
                  context.localizations.deliveryDelivered,
                  style: label,
                  color: context.colors.buttonPrimary.label,
                ),
              ],
            ),
          ),
          AppOutlinedButton(
            onPressed: busy ? null : onFailed,
            child: AppText(
              context.localizations.deliveryFailed,
              style: label,
              color: busy
                  ? context.colors.buttonDisabledLabel
                  : context.colors.buttonRed.onSoft,
            ),
          ),
        ],
        OrderStatus.delivered ||
        OrderStatus.noAnswer ||
        OrderStatus.rejected => const [],
      },
    );
  }
}
