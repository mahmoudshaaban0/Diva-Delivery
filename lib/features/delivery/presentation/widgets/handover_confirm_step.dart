import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_proof_thumbs.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_summary_card.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 05 "تأكيد التسليم" (without the location check): the
/// summary and the photos, before the swipe in the footer.
class HandoverConfirmStep extends StatelessWidget {
  const HandoverConfirmStep({
    required this.order,
    required this.isBankTransfer,
    required this.photos,
    required this.onEditPhotos,
    this.collectedAmount,
    super.key,
  });

  final OrderModel order;
  final bool isBankTransfer;
  final double? collectedAmount;
  final List<ProofPhoto> photos;
  final VoidCallback onEditPhotos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20.h,
      children: [
        HandoverSummaryCard(
          order: order,
          isBankTransfer: isBankTransfer,
          collectedAmount: collectedAmount,
        ),
        HandoverProofThumbs(photos: photos, onEdit: onEditPhotos),
      ],
    );
  }
}
