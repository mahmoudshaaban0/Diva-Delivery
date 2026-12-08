import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_photo_slot.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_tip.dart';

/// Figma Flow 05 "إثبات التسليم": two photos side by side — the order and
/// the house (individual), or the storefront and the signed invoice
/// (business).
class HandoverProofStep extends StatelessWidget {
  const HandoverProofStep({
    required this.kinds,
    required this.photos,
    required this.isBusiness,
    required this.onCapture,
    required this.onRetry,
    super.key,
  });

  final List<ProofPhotoKind> kinds;
  final Map<ProofPhotoKind, ProofPhoto> photos;
  final bool isBusiness;
  final ValueChanged<ProofPhotoKind> onCapture;
  final ValueChanged<ProofPhotoKind> onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20.h,
      children: [
        HandoverTip(
          message: isBusiness
              ? context.localizations.handoverProofTipBusiness
              : context.localizations.handoverProofTipIndividual,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.w,
          children: [
            for (final kind in kinds)
              Expanded(
                child: HandoverPhotoSlot(
                  label: switch (kind) {
                    ProofPhotoKind.order =>
                      context.localizations.handoverPhotoOrder,
                    ProofPhotoKind.house =>
                      context.localizations.handoverPhotoHouse,
                    ProofPhotoKind.storefront =>
                      context.localizations.handoverPhotoStorefront,
                    ProofPhotoKind.signedInvoice =>
                      context.localizations.handoverPhotoInvoice,
                    ProofPhotoKind.transferReceipt =>
                      context.localizations.handoverReceiptPhoto,
                  },
                  photo: photos[kind],
                  onCapture: () => onCapture(kind),
                  onRetry: () => onRetry(kind),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
