import 'dart:async';

import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/cubit/base_state.dart';
import 'package:diva_driver/core/design_system/atoms/app_filled_button.dart';
import 'package:diva_driver/core/design_system/atoms/app_icon_badge.dart';
import 'package:diva_driver/core/design_system/molecules/app_radio_row.dart';
import 'package:diva_driver/core/design_system/organisms/app_bottom_sheet.dart';
import 'package:diva_driver/core/design_system/organisms/app_status_sheet.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/design_system/tokens/app_spacing.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/delivery/data/models/failure_reason_model.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/delivery_cubit.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/handover_cubit.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/delivery_failed_photos.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/delivery_reasons_error.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/delivery_reasons_skeleton.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/handover_camera_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "تعذّر التسليم": pick why (reasons from `/api/courier/orders/reasons`),
/// take at least one photo (the server requires it) and send it. Needs the
/// [DeliveryCubit] above it (`BlocProvider.value`). "تأكيد" stays disabled
/// until a reason is picked and a photo is taken.
/// Each reason goes to `/orders/no-answer` or `/orders/refused`
/// ([FailureReasonModel.isRefusal]).
class DeliveryFailedSheet extends StatefulWidget {
  const DeliveryFailedSheet({super.key});

  @override
  State<DeliveryFailedSheet> createState() => _DeliveryFailedSheetState();
}

class _DeliveryFailedSheetState extends State<DeliveryFailedSheet> {
  FailureReasonModel? _reason;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<DeliveryCubit>().loadReasons());
  }

  /// Opens the camera for [slot]; camera off shows "فتح الإعدادات".
  Future<void> _onCapture(int slot) async {
    final cubit = context.read<DeliveryCubit>();
    final result = await cubit.captureFailurePhoto(slot);
    if (result == HandoverCapture.cameraDenied && mounted) {
      await showAppBottomSheet<void>(
        context: context,
        size: AppSheetSize.wrap,
        child: HandoverCameraSheet(
          onOpenSettings: () {
            Navigator.of(context).pop();
            unawaited(cubit.openSettings());
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryCubit, DeliveryState>(
      builder: (context, state) => AppStatusSheet(
        iconAsset: Assets.vectorsIcPackage26,
        tone: AppIconBadgeTone.error,
        title: context.localizations.deliveryFailedTitle,
        subtitle: context.localizations.deliveryFailedText,
        content: switch (state.reasonsStatus) {
          AppStatus.failure => DeliveryReasonsError(
            onRetry: context.read<DeliveryCubit>().loadReasons,
          ),
          AppStatus.success => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8.h,
            children: [
              for (final reason in state.reasons)
                AppRadioRow(
                  label: reason.name,
                  selected: _reason == reason,
                  onTap: state.isUpdating
                      ? () {}
                      : () => setState(() => _reason = reason),
                ),
              gapH12,
              DeliveryFailedPhotos(
                photos: state.failurePhotos,
                onCapture: (slot) =>
                    state.isUpdating ? null : unawaited(_onCapture(slot)),
              ),
            ],
          ),
          AppStatus.initial ||
          AppStatus.loading => const DeliveryReasonsSkeleton(),
        },
        primaryLabel: context.localizations.deliveryFailedAction,
        primaryVariant: AppFilledVariant.red,
        isPrimaryLoading: state.isUpdating,
        onPrimary: _reason == null || state.failurePhotos.isEmpty
            ? null
            : () => context.read<DeliveryCubit>().reportFailure(_reason!),
        secondaryLabel: context.localizations.cancel,
        onSecondary: () => Navigator.of(context).pop(),
      ),
    );
  }
}
