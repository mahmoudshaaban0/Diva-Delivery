import 'dart:io';

import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/atoms/app_dashed_border.dart';
import 'package:diva_driver/core/design_system/atoms/app_svg_icon.dart';
import 'package:diva_driver/core/design_system/atoms/app_text.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/design_system/tokens/app_insets.dart';
import 'package:diva_driver/core/design_system/tokens/app_radius.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

/// Figma `Courier/Photo Slot`: Empty (مطلوبة) · Captured (tick +
/// "إعادة"). Photos are sent with the final request (handover, or a
/// failed delivery), so the slot has no upload states.
class HandoverPhotoSlot extends StatelessWidget {
  const HandoverPhotoSlot({
    required this.label,
    required this.path,
    required this.onCapture,
    this.isRequired = true,
    super.key,
  });

  final String label;

  /// The photo file on the device; null until the courier takes it.
  final String? path;

  /// The empty slot's caption: "مطلوبة" or "اختيارية".
  final bool isRequired;

  /// Opens the camera (empty slot, or "إعادة" to retake).
  final VoidCallback onCapture;

  static const double _height = 132;

  @override
  Widget build(BuildContext context) {
    final current = path;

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
              border: Border.all(color: context.colors.surfaceStroke),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(current),
                  fit: BoxFit.cover,
                  cacheWidth: 600,
                  errorBuilder: (_, _, _) =>
                      ColoredBox(color: context.colors.brandPrimaryTint),
                ),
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
              ],
            ),
          ),
        // Label at the start, status or action at the end; each gets up to
        // half the width so "إعادة" never hides the label.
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
                child: current == null
                    ? AppText(
                        isRequired
                            ? context.localizations.handoverPhotoRequired
                            : context.localizations.photoOptional,
                        style: context.typography.bodyXS,
                        color: context.colors.textCaption,
                      )
                    : Semantics(
                        button: true,
                        child: GestureDetector(
                          onTap: onCapture,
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
                                  color: context.colors.brandPrimary,
                                ),
                                AppText(
                                  context.localizations.handoverRetake,
                                  style: context.typography.subtitleXS,
                                  color: context.colors.brandPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
