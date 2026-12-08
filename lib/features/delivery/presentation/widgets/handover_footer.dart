import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_filled_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/molecules/app_swipe_button.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_footer_bar.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';

/// The pinned footer of each Flow 05 page: "متابعة" (yellow "متابعة بمبلغ
/// مختلف" for a different cash amount, disabled until the page is
/// complete) with a caption, or the "اسحب لتأكيد التسليم" swipe.
class HandoverFooter extends StatelessWidget {
  const HandoverFooter({
    required this.state,
    required this.onContinue,
    required this.onSubmit,
    super.key,
  });

  final HandoverState state;
  final VoidCallback onContinue;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final amount = state.cashAmount;
    final canContinue = switch (state.step) {
      HandoverStep.method => true,
      HandoverStep.cash => amount != null && amount > 0,
      HandoverStep.bank => state.hasPhotos(const [
        ProofPhotoKind.transferReceipt,
      ]),
      HandoverStep.proof => state.hasPhotos(state.proofKinds),
      HandoverStep.confirm || HandoverStep.done => false,
    };
    final isDifferent =
        state.step == HandoverStep.cash &&
        canContinue &&
        state.cashDifference != 0;
    final caption = switch (state.step) {
      HandoverStep.proof when state.hasFailedUploads =>
        context.localizations.handoverUploadLater,
      HandoverStep.proof when state.remainingPhotos > 0 =>
        context.localizations.handoverPhotosRemaining(state.remainingPhotos),
      HandoverStep.bank when state.hasFailedUploads =>
        context.localizations.handoverUploadLater,
      HandoverStep.confirm => context.localizations.handoverNoEditAfter,
      _ => null,
    };
    final variant = isDifferent
        ? AppFilledVariant.yellow
        : AppFilledVariant.primary;
    final label = context.typography.subtitleM.copyWith(
      fontWeight: FontWeight.w700,
    );

    return AppFooterBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12.h,
        children: [
          if (caption != null)
            AppText(
              caption,
              style: context.typography.bodyXS,
              color: context.colors.textCaption,
              textAlign: TextAlign.center,
            ),
          if (state.step == HandoverStep.confirm)
            AppSwipeButton(
              label: context.localizations.handoverSwipeToConfirm,
              state: state.isSubmitting
                  ? AppSwipeButtonState.checking
                  : AppSwipeButtonState.idle,
              onSwiped: onSubmit,
            )
          else
            AppFilledButton(
              variant: variant,
              onPressed: canContinue ? onContinue : null,
              child: AppText(
                isDifferent
                    ? context.localizations.handoverContinueDifferent
                    : context.localizations.handoverContinue,
                style: label,
                color: canContinue
                    ? isDifferent
                          ? context.colors.buttonYellow.label
                          : context.colors.buttonPrimary.label
                    : context.colors.buttonDisabledLabel,
              ),
            ),
        ],
      ),
    );
  }
}
