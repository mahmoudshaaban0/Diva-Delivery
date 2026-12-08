import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/formatters/ltr_formatter.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma `Courier/Text Area`: an optional multi-line note with a
/// character counter.
class HandoverNoteField extends StatelessWidget {
  const HandoverNoteField({
    required this.controller,
    required this.length,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;

  /// Characters typed so far (for the counter).
  final int length;
  final ValueChanged<String> onChanged;

  static const int maxLength = 200;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: AppRadius.r16,
      borderSide: BorderSide(color: context.colors.surfaceStroke),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.h,
      children: [
        AppText(
          context.localizations.handoverNoteLabel,
          style: context.typography.subtitleS,
        ),
        TextField(
          controller: controller,
          onChanged: onChanged,
          minLines: 3,
          maxLines: 3,
          maxLength: maxLength,
          buildCounter: (
            _, {
            required currentLength,
            required isFocused,
            maxLength,
          }) => null,
          style: context.typography.bodyM.copyWith(
            color: context.colors.textTitle,
          ),
          cursorColor: context.colors.textTitle,
          decoration: InputDecoration(
            hintText: context.localizations.handoverNoteHint,
            hintStyle: context.typography.bodyM.copyWith(
              color: context.colors.textCaption,
            ),
            filled: true,
            fillColor: context.colors.surfaceCard,
            contentPadding: AppInsets.symmetric(horizontal: 16, vertical: 12),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: BorderSide(color: context.colors.brandPrimary),
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppText(
            // "0 / 200" reads left to right in both languages.
            LtrFormatter.isolate(
              context.localizations.handoverNoteCounter(
                '$length',
                '$maxLength',
              ),
            ),
            style: context.typography.bodyXS,
            color: context.colors.textCaption,
          ),
        ),
      ],
    );
  }
}
