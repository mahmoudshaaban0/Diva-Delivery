import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma `Courier/Stepper`: numbered steps joined by a line, starting at
/// the reading start. Done steps are green with a tick, the current one is
/// filled with a ring, the rest are outlined.
class HandoverStepper extends StatelessWidget {
  const HandoverStepper({
    required this.labels,
    required this.current,
    super.key,
  });

  final List<String> labels;

  /// 1-based index of the current step.
  final int current;

  static const double _circle = 28;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < labels.length; index++)
          Expanded(
            child: Column(
              spacing: 6.h,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: index == 0
                            ? Colors.transparent
                            : index + 1 < current
                            ? context.colors.systemGreen
                            : index + 1 == current
                            ? context.colors.buttonPrimary.fill
                            : context.colors.surfaceLine,
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: _circle,
                      height: _circle,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index + 1 < current
                            ? context.colors.systemGreenText
                            : index + 1 == current
                            ? context.colors.buttonPrimary.fill
                            : context.colors.surfaceCard,
                        border: index + 1 < current
                            ? null
                            : index + 1 == current
                            ? Border.all(
                                color: context.colors.brandPrimary200,
                                width: 4,
                              )
                            : Border.all(
                                color: context.colors.surfaceStroke,
                                width: 1.5,
                              ),
                      ),
                      child: index + 1 < current
                          ? AppSvgIcon(
                              Assets.vectorsIcTick14,
                              size: 14,
                              color: context.colors.textAlwaysWhite,
                            )
                          : AppText(
                              '${index + 1}',
                              style: context.typography.title4XS,
                              color: index + 1 == current
                                  ? context.colors.buttonPrimary.label
                                  : context.colors.textCaption,
                            ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: index == labels.length - 1
                            ? Colors.transparent
                            : index + 1 < current
                            ? context.colors.systemGreen
                            : context.colors.surfaceLine,
                      ),
                    ),
                  ],
                ),
                AppText(
                  labels[index],
                  style: index + 1 == current
                      ? context.typography.subtitleXS
                      : context.typography.bodyXS,
                  color: index + 1 < current
                      ? context.colors.systemGreenText
                      : index + 1 == current
                      ? context.colors.textTitle
                      : context.colors.textCaption,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
