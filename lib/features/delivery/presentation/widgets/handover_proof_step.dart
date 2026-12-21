import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/delivery/data/models/proof_photo_model.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/handover_state.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/handover_photo_slot.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/handover_tip.dart';
import 'package:flutter/material.dart';

/// Figma Flow 05 "إثبات التسليم": the photos two per row — the order and
/// the house (individual), or the order, the storefront and the signed
/// invoice (business; the third sits alone at the start of the next row).
class HandoverProofStep extends StatelessWidget {
  const HandoverProofStep({
    required this.kinds,
    required this.photos,
    required this.isBusiness,
    required this.onCapture,
    super.key,
  });

  final List<ProofPhotoKind> kinds;
  final Map<ProofPhotoKind, ProofPhoto> photos;
  final bool isBusiness;
  final ValueChanged<ProofPhotoKind> onCapture;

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
        for (var row = 0; row < kinds.length; row += 2)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12.w,
            children: [
              for (final kind in kinds.skip(row).take(2))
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
                    path: photos[kind]?.path,
                    onCapture: () => onCapture(kind),
                  ),
                ),
              // Keeps a lone last photo at half width.
              if (row + 1 == kinds.length) const Spacer(),
            ],
          ),
      ],
    );
  }
}
