import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_amount_field.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_due_card.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_note_field.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_notice.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma Flow 05 "التحصيل نقدًا": the cash actually received. A different
/// amount adds the yellow notice and an optional note.
class HandoverCashStep extends StatelessWidget {
  const HandoverCashStep({
    required this.order,
    required this.amountController,
    required this.noteController,
    required this.difference,
    required this.isAmountEmpty,
    required this.noteLength,
    required this.onAmountChanged,
    required this.onNoteChanged,
    super.key,
  });

  final OrderModel order;
  final TextEditingController amountController;
  final TextEditingController noteController;

  /// Cash minus the total.
  final double difference;
  final bool isAmountEmpty;
  final int noteLength;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<String> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20.h,
      children: [
        HandoverDueCard(
          order: order,
          label: context.localizations.handoverDueCollect,
        ),
        HandoverAmountField(
          controller: amountController,
          difference: difference,
          isEmpty: isAmountEmpty,
          onChanged: onAmountChanged,
        ),
        if (!isAmountEmpty && difference != 0) ...[
          HandoverNotice(
            message: context.localizations.handoverDifferenceNotice,
          ),
          HandoverNoteField(
            controller: noteController,
            length: noteLength,
            onChanged: onNoteChanged,
          ),
        ],
      ],
    );
  }
}
