import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma `Courier/Option Card`: a big single-choice option with an icon,
/// a title and a description (Selected · Default).
class HandoverOptionCard extends StatelessWidget {
  const HandoverOptionCard({
    required this.title,
    required this.description,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String title;
  final String description;

  /// A 22-px SVG icon.
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: _duration,
          padding: AppInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.surfaceCard,
            borderRadius: AppRadius.r20,
            border: Border.all(
              color: selected
                  ? context.colors.brandPrimary
                  : context.colors.surfaceStroke,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            spacing: 12.w,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.colors.brandPrimaryTint,
                  borderRadius: AppRadius.r12,
                ),
                child: AppSvgIcon(
                  iconAsset,
                  size: 22,
                  color: context.colors.textTitle,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2.h,
                  children: [
                    AppText(title, style: context.typography.subtitleM),
                    AppText(
                      description,
                      style: context.typography.bodyS,
                      color: context.colors.textSubTitle,
                    ),
                  ],
                ),
              ),
              // Same radio as `AppRadioRow`: a 6-px ring when selected.
              AnimatedContainer(
                duration: _duration,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.surfaceCard,
                  border: Border.all(
                    color: selected
                        ? context.colors.brandPrimary
                        : context.colors.textCaption,
                    width: selected ? 6 : 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
