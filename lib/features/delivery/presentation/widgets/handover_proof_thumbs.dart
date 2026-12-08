import 'dart:io';

import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';

/// Figma "إثباتات التسليم": the photos taken, with "تعديل" to go back and
/// retake them.
class HandoverProofThumbs extends StatelessWidget {
  const HandoverProofThumbs({
    required this.photos,
    required this.onEdit,
    super.key,
  });

  final List<ProofPhoto> photos;
  final VoidCallback onEdit;

  static const double _thumb = 76;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surfaceCard,
        borderRadius: AppRadius.r20,
        border: Border.all(color: context.colors.surfaceStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12.h,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  context.localizations.handoverProofs,
                  style: context.typography.subtitleS,
                ),
              ),
              Semantics(
                button: true,
                child: GestureDetector(
                  onTap: onEdit,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: AppInsets.symmetric(vertical: 4),
                    child: AppText(
                      context.localizations.handoverEdit,
                      style: context.typography.subtitleXS,
                      color: context.colors.brandPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final photo in photos)
                ClipRRect(
                  borderRadius: AppRadius.r12,
                  child: Image.file(
                    File(photo.path),
                    width: _thumb,
                    height: _thumb,
                    fit: BoxFit.cover,
                    cacheWidth: 240,
                    errorBuilder: (_, _, _) => Container(
                      width: _thumb,
                      height: _thumb,
                      color: context.colors.brandPrimaryTint,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
