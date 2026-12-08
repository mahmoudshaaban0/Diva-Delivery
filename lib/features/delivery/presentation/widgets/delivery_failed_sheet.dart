import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_filled_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_icon_badge.dart';
import 'package:limitless_code_template/core/design_system/molecules/app_radio_row.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_status_sheet.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/delivery_cubit.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// "تعذّر التسليم": pick why (no answer / refused) and send it. Needs the
/// [DeliveryCubit] above it (`BlocProvider.value`). "تأكيد" stays
/// disabled until a reason is picked.
///
/// NOTE: a simple stand-in until Flow 05 (photos, more reasons).
class DeliveryFailedSheet extends StatefulWidget {
  const DeliveryFailedSheet({super.key});

  @override
  State<DeliveryFailedSheet> createState() => _DeliveryFailedSheetState();
}

class _DeliveryFailedSheetState extends State<DeliveryFailedSheet> {
  OrderStatus? _reason;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryCubit, DeliveryState>(
      builder: (context, state) => AppStatusSheet(
        iconAsset: Assets.vectorsIcPackage26,
        tone: AppIconBadgeTone.error,
        title: context.localizations.deliveryFailedTitle,
        subtitle: context.localizations.deliveryFailedText,
        content: Column(
          spacing: 8.h,
          children: [
            for (final reason in [OrderStatus.noAnswer, OrderStatus.rejected])
              AppRadioRow(
                label: reason == OrderStatus.noAnswer
                    ? context.localizations.deliveryReasonNoAnswer
                    : context.localizations.deliveryReasonRejected,
                selected: _reason == reason,
                onTap: state.isUpdating
                    ? () {}
                    : () => setState(() => _reason = reason),
              ),
          ],
        ),
        primaryLabel: context.localizations.deliveryFailedAction,
        primaryVariant: AppFilledVariant.red,
        isPrimaryLoading: state.isUpdating,
        onPrimary: _reason == null
            ? null
            : () => context.read<DeliveryCubit>().updateStatus(_reason!),
        secondaryLabel: context.localizations.cancel,
        onSecondary: () => Navigator.of(context).pop(),
      ),
    );
  }
}
