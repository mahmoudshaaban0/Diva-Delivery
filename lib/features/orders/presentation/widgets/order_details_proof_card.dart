import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/atoms/app_tone_icon.dart';
import 'package:diva_driver/core/design_system/molecules/app_info_card.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/orders/data/models/order_details_model.dart';
import 'package:diva_driver/features/orders/presentation/widgets/order_proof_photo.dart';
import 'package:flutter/material.dart';

/// "إثبات التسليم" (delivered orders): every photo taken at delivery
/// (`proofs`, plus the transfer receipt), two per row.
class OrderDetailsProofCard extends StatelessWidget {
  const OrderDetailsProofCard({required this.details, super.key});

  final OrderDetailsModel details;

  @override
  Widget build(BuildContext context) {
    return AppInfoCard(
      title: context.localizations.proofOfDelivery,
      icon: const AppToneIcon(
        iconAsset: Assets.vectorsIcImage16,
        tone: AppTone.green,
      ),
      rows: [
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: [
              for (final proof in details.proofs)
                SizedBox(
                  width: (constraints.maxWidth - 12.w) / 2,
                  child: OrderProofPhoto(
                    url: proof.url,
                    caption: switch (proof.type) {
                      OrderProofType.order =>
                        context.localizations.proofOrderPhoto,
                      OrderProofType.house =>
                        context.localizations.proofHomePhoto,
                      OrderProofType.storefront =>
                        context.localizations.proofStorefrontPhoto,
                      OrderProofType.signedInvoice =>
                        context.localizations.proofInvoicePhoto,
                      OrderProofType.communication =>
                        context.localizations.proofCommunicationPhoto,
                      OrderProofType.transferReceipt =>
                        context.localizations.proofReceiptPhoto,
                      OrderProofType.other => context.localizations.proofPhoto,
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
