import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_page_header.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// The page header for each Flow 05 page: title, description and back.
class HandoverHeader extends StatelessWidget {
  const HandoverHeader({
    required this.step,
    required this.customerType,
    required this.onBack,
    super.key,
  });

  final HandoverStep step;
  final CustomerType customerType;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return AppPageHeader(
      onBack: onBack,
      title: switch (step) {
        HandoverStep.method => context.localizations.handoverCollectTitle,
        HandoverStep.cash => context.localizations.handoverCashTitle,
        HandoverStep.bank => context.localizations.handoverBankTitle,
        HandoverStep.proof => context.localizations.handoverProofTitle,
        HandoverStep.confirm ||
        HandoverStep.done => context.localizations.handoverConfirmTitle,
      },
      subtitle: switch (step) {
        HandoverStep.method => context.localizations.handoverCollectSubtitle,
        HandoverStep.cash => context.localizations.handoverCashSubtitle,
        HandoverStep.bank => context.localizations.handoverBankSubtitle,
        HandoverStep.proof =>
          customerType == CustomerType.business
              ? context.localizations.handoverProofSubtitleBusiness
              : context.localizations.handoverProofSubtitleIndividual,
        HandoverStep.confirm ||
        HandoverStep.done => context.localizations.handoverConfirmSubtitle,
      },
    );
  }
}
