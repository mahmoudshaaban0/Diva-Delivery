import 'dart:io';

import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_dashed_border.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';

/// Figma `Courier/Photo Slot`: Empty (مطلوبة) · Uploading (progress) ·
/// Captured (tick + "إعادة") · Failed ("فشل الرفع" + "إعادة المحاولة").
class HandoverPhotoSlot extends StatelessWidget {
  const HandoverPhotoSlot({
    required this.label,
    required this.photo,
    required this.onCapture,
    required this.onRetry,
    super.key,
  });

  final String label;

  /// Null until the courier takes it.
  final ProofPhoto? photo;

  /// Opens the camera (empty slot, or "إعادة" to retake).
  final VoidCallback onCapture;

  /// Uploads a failed photo again.
  final VoidCallback onRetry;

  static const double _height = 132;

  @override
  Widget build(BuildContext context) {
    final current = photo;
    final status = current?.status;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.h,
      children: [
        if (current == null)
          Semantics(
            button: true,
            label: label,
            child: GestureDetector(
              onTap: onCapture,
              child: AppDashedBorder(
                color: context.colors.brandPrimary,
                borderRadius: AppRadius.r20,
                child: Container(
                  height: _height,
                  decoration: BoxDecoration(
                    color: context.colors.brandPrimaryTint,
                    borderRadius: AppRadius.r20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8.h,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.colors.buttonPrimary.fill,
                        ),
                        child: AppSvgIcon(
                          Assets.vectorsIcCamera22,
                          size: 22,
                          color: context.colors.buttonPrimary.label,
                        ),
                      ),
                      AppText(
                        context.localizations.handoverTapToCapture,
                        style: context.typography.subtitleXS,
                        color: context.colors.brandPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          Container(
            height: _height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: AppRadius.r20,
              border: status == ProofUploadStatus.failed
                  ? Border.all(color: context.colors.systemRed, width: 2)
                  : Border.all(color: context.colors.surfaceStroke),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(current.path),
                  fit: BoxFit.cover,
                  cacheWidth: 600,
                  errorBuilder: (_, _, _) =>
                      ColoredBox(color: context.colors.brandPrimaryTint),
                ),
                if (status == ProofUploadStatus.uploading)
                  ColoredBox(
                    color: Colors.black.withValues(alpha: 0.45),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8.h,
                      children: [
                        SizedBox(
                          width: 92.w,
                          child: ClipRRect(
                            borderRadius: AppRadius.rfull,
                            child: LinearProgressIndicator(
                              value: current.progress,
                              minHeight: 4,
                              color: context.colors.textAlwaysWhite,
                              backgroundColor: context
                                  .colors
                                  .textAlwaysWhiteMeta
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                        AppText(
                          context.localizations.handoverUploading(
                            '${(current.progress * 100).round()}',
                          ),
                          style: context.typography.subtitleXS,
                          color: context.colors.textAlwaysWhite,
                        ),
                      ],
                    ),
                  ),
                if (status == ProofUploadStatus.uploaded)
                  PositionedDirectional(
                    top: 9,
                    start: 9,
                    child: Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colors.buttonGreen.fill,
                        border: Border.all(
                          color: context.colors.surfaceCard,
                          width: 2,
                        ),
                      ),
                      child: AppSvgIcon(
                        Assets.vectorsIcTick14,
                        size: 14,
                        color: context.colors.textAlwaysWhite,
                      ),
                    ),
                  ),
                if (status == ProofUploadStatus.failed)
                  PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: Container(
                      padding: AppInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: context.colors.systemRedBg,
                        borderRadius: AppRadius.rfull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4.w,
                        children: [
                          AppSvgIcon(
                            Assets.vectorsIcInformationCircle14,
                            size: 14,
                            color: context.colors.systemRedText,
                          ),
                          AppText(
                            context.localizations.handoverUploadFailed,
                            style: context.typography.subtitleXS,
                            color: context.colors.systemRedText,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        // Label at the start, status or action at the end; each gets up to
        // half the width so "إعادة المحاولة" never hides the label.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 4.w,
          children: [
            Flexible(
              child: AppText(
                label,
                style: context.typography.subtitleS,
                maxLines: 1,
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: switch (status) {
                  null => AppText(
                    context.localizations.handoverPhotoRequired,
                    style: context.typography.bodyXS,
                    color: context.colors.textCaption,
                  ),
                  ProofUploadStatus.uploading => AppText(
                    context.localizations.handoverDontClose,
                    style: context.typography.bodyXS,
                    color: context.colors.textCaption,
                  ),
                  ProofUploadStatus.uploaded ||
                  ProofUploadStatus.failed => Semantics(
                    button: true,
                    child: GestureDetector(
                      onTap: status == ProofUploadStatus.failed
                          ? onRetry
                          : onCapture,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: AppInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4.w,
                          children: [
                            AppSvgIcon(
                              Assets.vectorsIcRefresh14,
                              size: 14,
                              color: status == ProofUploadStatus.failed
                                  ? context.colors.systemRedText
                                  : context.colors.brandPrimary,
                            ),
                            AppText(
                              status == ProofUploadStatus.failed
                                  ? context.localizations.retry
                                  : context.localizations.handoverRetake,
                              style: context.typography.subtitleXS,
                              color: status == ProofUploadStatus.failed
                                  ? context.colors.systemRedText
                                  : context.colors.brandPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
