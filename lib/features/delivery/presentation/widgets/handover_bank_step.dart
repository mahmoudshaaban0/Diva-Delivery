import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_due_card.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_photo_slot.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 05 "التحويل البنكي": the amount and a photo of the transfer
/// receipt. The company account card is left out until the API sends the
/// bank details.
class HandoverBankStep extends StatelessWidget {
  const HandoverBankStep({
    required this.order,
    required this.receipt,
    required this.onCapture,
    required this.onRetry,
    super.key,
  });

  final OrderModel order;
  final ProofPhoto? receipt;
  final VoidCallback onCapture;
  final VoidCallback onRetry;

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
          photo: receipt,
          onCapture: onCapture,
          onRetry: onRetry,
        ),
      ],
    );
  }
}
