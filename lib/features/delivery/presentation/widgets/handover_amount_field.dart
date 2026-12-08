import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:limitless_code_template/core/constants/app_regex.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/formatters/amount_formatter.dart';
import 'package:limitless_code_template/core/formatters/western_digits_formatter.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma `Courier/Amount Field`: the cash received, in big digits after
/// the riyal symbol. The border and the helper follow [difference] (cash
/// minus the total): Match (green) · Short (red) · Over (yellow).
class HandoverAmountField extends StatelessWidget {
  const HandoverAmountField({
    required this.controller,
    required this.difference,
    required this.isEmpty,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final double difference;

  /// Nothing typed yet: neutral border, no helper.
  final bool isEmpty;
  final ValueChanged<String> onChanged;

  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final tone = isEmpty
        ? context.colors.surfaceStroke
        : difference == 0
        ? context.colors.systemGreen
        : difference < 0
        ? context.colors.systemRed
        : context.colors.systemYellow;
    final helperColor = difference == 0
        ? context.colors.systemGreenText
        : difference < 0
        ? context.colors.systemRedText
        : context.colors.systemYellowText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.h,
      children: [
        AppText(
          context.localizations.handoverReceivedAmount,
          style: context.typography.subtitleS,
        ),
        AnimatedContainer(
          duration: _duration,
          height: 72,
          padding: AppInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: context.colors.surfaceCard,
            borderRadius: AppRadius.r20,
            border: Border.all(color: tone, width: 1.5),
          ),
          // The riyal symbol always sits left of the number.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              spacing: 2.w,
              children: [
                AppSvgIcon(
                  Assets.vectorsIcRiyal,
                  size: 26,
                  color: context.colors.textTitle,
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      const WesternDigitsFormatter(),
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        // Arabic keyboards type "٫" or "," as the decimal
                        // point.
                        final text = newValue.text
                            .replaceAll('٫', '.')
                            .replaceAll(',', '.');
                        if (!AppRegex.amountInput.hasMatch(text)) {
                          return oldValue;
                        }
                        return newValue.copyWith(text: text);
                      }),
                    ],
                    style: context.typography.titleHero.copyWith(
                      color: context.colors.textTitle,
                    ),
                    cursorColor: context.colors.textTitle,
                    decoration: InputDecoration.collapsed(
                      hintText: AmountFormatter.input(0),
                      hintStyle: context.typography.titleHero.copyWith(
                        color: context.colors.textCaption,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!isEmpty)
          Row(
            spacing: 4.w,
            children: [
              AppSvgIcon(
                difference == 0
                    ? Assets.vectorsIcTick16
                    : Assets.vectorsIcInformationCircle16,
                size: 16,
                color: helperColor,
              ),
              Flexible(
                child: AppText(
                  difference == 0
                      ? context.localizations.handoverAmountMatch
                      : difference < 0
                      ? context.localizations.handoverAmountShort(
                          AmountFormatter.money(difference.abs()),
                        )
                      : context.localizations.handoverAmountOver(
                          AmountFormatter.money(difference),
                        ),
                  style: context.typography.bodyS,
                  color: helperColor,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
