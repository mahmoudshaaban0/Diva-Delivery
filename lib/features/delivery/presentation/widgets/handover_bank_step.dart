import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/handover_state.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/handover_due_card.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/handover_photo_slot.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:flutter/material.dart';

/// Figma Flow 05 "التحويل البنكي": the amount and a photo of the transfer
/// receipt. The company account card is left out until the API sends the
/// bank details.
class HandoverBankStep extends StatelessWidget {
  const HandoverBankStep({
    required this.order,
    required this.receipt,
    required this.onCapture,
    super.key,
  });

  final OrderModel order;
  final ProofPhoto? receipt;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20.h,
      children: [
        HandoverDueCard(
          order: order,
          label: context.localizations.handoverDueTransfer,
        ),
        HandoverPhotoSlot(
          label: context.localizations.handoverReceiptPhoto,
          path: receipt?.path,
          onCapture: onCapture,
        ),
      ],
    );
  }
}
