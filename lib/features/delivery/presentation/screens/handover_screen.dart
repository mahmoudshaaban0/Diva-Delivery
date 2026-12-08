import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:limitless_code_template/core/config/di/injectable.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_bottom_sheet.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_load_error_view.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_page_header.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_toast.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/routing/app_routes.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_cubit.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_bank_step.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_camera_sheet.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_cash_step.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_confirm_step.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_done_view.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_footer.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_header.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_method_step.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_proof_step.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_skeleton.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/handover_stepper.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma: Flow 05 · "التسليم والتحصيل" (without the location check).
/// Opened from "تم التسليم" on the delivery screen. One screen walks
/// through the pages (collection for unpaid cash orders → proof photos →
/// confirm → done); back goes to the previous page. Full screen (no tab
/// bar).
class HandoverScreen extends StatefulWidget {
  const HandoverScreen({required this.id, this.order, super.key});

  final String id;

  /// The order from the delivery screen.
  final OrderModel? order;

  @override
  State<HandoverScreen> createState() => _HandoverScreenState();
}

class _HandoverScreenState extends State<HandoverScreen> {
  final HandoverCubit _cubit = getIt<HandoverCubit>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.start(widget.id, widget.order));
    // `start` fills the amount synchronously when the order was passed in.
    _amountController.text = _cubit.state.cashText;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    unawaited(_cubit.close());
    super.dispose();
  }

  void _onBack() {
    if (_cubit.state.step == HandoverStep.done) {
      context.goNamed(AppRoutes.home.name);
    } else if (!_cubit.back()) {
      context.pop();
    }
  }

  Future<void> _onCapture(ProofPhotoKind kind) async {
    FocusScope.of(context).unfocus();
    final result = await _cubit.capture(kind);
    if (result == HandoverCapture.cameraDenied && mounted) {
      await showAppBottomSheet<void>(
        context: context,
        size: AppSheetSize.wrap,
        child: HandoverCameraSheet(
          onOpenSettings: () {
            Navigator.of(context).pop();
            unawaited(_cubit.openSettings());
          },
        ),
      );
    }
  }

  void _onContinue() {
    FocusScope.of(context).unfocus();
    _cubit.next();
  }

  /// Leaves this flow for the orders tab, then opens the next order's
  /// delivery screen on top of it.
  void _onNavigateNext(OrderModel next) {
    final router = GoRouter.of(context)..goNamed(AppRoutes.orders.name);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(
        router.pushNamed(
          AppRoutes.delivery.name,
          pathParameters: {'id': next.id},
          extra: next,
        ),
      ),
    );
  }

  Future<void> _onCallNext(OrderModel next) async {
    final called = await _cubit.callCustomer(next);
    if (!called && mounted) {
      context.showToast(message: context.localizations.callFailed);
    }
  }

  void _onStateChanged(BuildContext context, HandoverState state) {
    if (_amountController.text.isEmpty && state.cashText.isNotEmpty) {
      _amountController.text = state.cashText;
    }
  }

  void _onUploadFailed(BuildContext context, HandoverState state) {
    context.showToast(
      message: state.isOffline
          ? context.localizations.noInternetConnection
          : context.localizations.handoverUploadFailed,
      iconAsset: state.isOffline ? Assets.vectorsIcWifiOff20 : null,
      actionLabel: context.localizations.retry,
      onAction: () => unawaited(_cubit.retryFailedUploads()),
      bottomMargin: AppToast.aboveFooterMargin,
    );
  }

  void _onSubmitFailed(BuildContext context, HandoverState state) {
    context.showToast(
      message: state.isOffline
          ? context.localizations.noInternetConnection
          : context.localizations.handoverSubmitFailed,
      iconAsset: state.isOffline ? Assets.vectorsIcWifiOff20 : null,
      actionLabel: context.localizations.retry,
      onAction: () => unawaited(_cubit.submit()),
      bottomMargin: AppToast.aboveFooterMargin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<HandoverCubit, HandoverState>(
            listenWhen: (previous, current) =>
                previous.cashText != current.cashText,
            listener: _onStateChanged,
          ),
          BlocListener<HandoverCubit, HandoverState>(
            listenWhen: (previous, current) =>
                current.photos.values.any(
                  (photo) =>
                      photo.status == ProofUploadStatus.failed &&
                      previous.photos[photo.kind]?.status !=
                          ProofUploadStatus.failed,
                ) &&
                !current.isSubmitting,
            listener: _onUploadFailed,
          ),
          BlocListener<HandoverCubit, HandoverState>(
            listenWhen: (previous, current) =>
                previous.submitStatus != current.submitStatus &&
                current.submitStatus == AppStatus.failure,
            listener: _onSubmitFailed,
          ),
        ],
        child: BlocBuilder<HandoverCubit, HandoverState>(
          builder: (context, state) {
            final order = state.order;

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _onBack();
              },
              child: Scaffold(
                backgroundColor: context.colors.surfaceBg,
                body: SafeArea(
                  bottom: false,
                  child: order == null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppPageHeader(
                              title: context.localizations.handoverProofTitle,
                              onBack: () => context.pop(),
                            ),
                            Expanded(
                              child: state.status == AppStatus.failure
                                  ? AppLoadErrorView(
                                      isOffline: state.isOffline,
                                      onRetry: () =>
                                          unawaited(_cubit.getOrder(widget.id)),
                                      onContactSupport: () => context.showToast(
                                        message:
                                            context.localizations.comingSoon,
                                      ),
                                    )
                                  : SingleChildScrollView(
                                      padding: AppInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 24,
                                      ),
                                      child: const HandoverSkeleton(),
                                    ),
                            ),
                          ],
                        )
                      : state.step == HandoverStep.done
                      ? HandoverDoneView(
                          order: order,
                          isBankTransfer: state.isBankTransfer,
                          collectedAmount: state.collectedAmount,
                          nextOrder: state.nextOrder,
                          onHome: () => context.goNamed(AppRoutes.home.name),
                          onNavigateNext: _onNavigateNext,
                          onCallNext: (next) => unawaited(_onCallNext(next)),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HandoverHeader(
                              step: state.step,
                              customerType: order.customerType,
                              onBack: _onBack,
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: AppInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 24,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 20.h,
                                  children: [
                                    HandoverStepper(
                                      current: state.stepNumber,
                                      labels: [
                                        if (state.needsCollection)
                                          context
                                              .localizations
                                              .handoverStepCollect,
                                        context.localizations.handoverStepProof,
                                        context
                                            .localizations
                                            .handoverStepConfirm,
                                      ],
                                    ),
                                    switch (state.step) {
                                      HandoverStep.method => HandoverMethodStep(
                                        order: order,
                                        method: state.method,
                                        onSelect: _cubit.selectMethod,
                                      ),
                                      HandoverStep.cash => HandoverCashStep(
                                        order: order,
                                        amountController: _amountController,
                                        noteController: _noteController,
                                        difference: state.cashDifference,
                                        isAmountEmpty: state.cashAmount == null,
                                        noteLength: state.note.length,
                                        onAmountChanged: _cubit.setCashText,
                                        onNoteChanged: _cubit.setNote,
                                      ),
                                      HandoverStep.bank => HandoverBankStep(
                                        order: order,
                                        receipt:
                                            state.photos[ProofPhotoKind
                                                .transferReceipt],
                                        onCapture: () => unawaited(
                                          _onCapture(
                                            ProofPhotoKind.transferReceipt,
                                          ),
                                        ),
                                        onRetry: () => unawaited(
                                          _cubit.uploadPhoto(
                                            ProofPhotoKind.transferReceipt,
                                          ),
                                        ),
                                      ),
                                      HandoverStep.proof => HandoverProofStep(
                                        kinds: state.proofKinds,
                                        photos: state.photos,
                                        isBusiness:
                                            order.customerType ==
                                            CustomerType.business,
                                        onCapture: (kind) =>
                                            unawaited(_onCapture(kind)),
                                        onRetry: (kind) =>
                                            unawaited(_cubit.uploadPhoto(kind)),
                                      ),
                                      HandoverStep.confirm ||
                                      HandoverStep.done => HandoverConfirmStep(
                                        order: order,
                                        isBankTransfer: state.isBankTransfer,
                                        collectedAmount: state.collectedAmount,
                                        photos: [
                                          for (final kind
                                              in state.requiredKinds)
                                            ?state.photos[kind],
                                        ],
                                        onEditPhotos: () =>
                                            _cubit.goTo(HandoverStep.proof),
                                      ),
                                    },
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                bottomNavigationBar:
                    order == null || state.step == HandoverStep.done
                    ? null
                    : HandoverFooter(
                        state: state,
                        onContinue: _onContinue,
                        onSubmit: () => unawaited(_cubit.submit()),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
