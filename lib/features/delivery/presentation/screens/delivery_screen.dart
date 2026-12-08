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
import 'package:limitless_code_template/core/routing/app_routes.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/delivery_cubit.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_actions.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_collect_card.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_customer_card.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_failed_sheet.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_heading.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_map.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_panel.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_skeleton.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Figma: Flow 04 · "تنفيذ الطلب حتى الوصول", without the location check:
/// the map (courier + customer) under a panel whose actions follow the
/// order's status. Full screen (no tab bar). "تم التسليم" opens Flow 05
/// (`HandoverScreen`); "تعذّر التسليم" goes back to the orders tab, which
/// reloads.
class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({required this.id, this.order, super.key});

  final String id;

  /// The tapped order, shown right away while the details load.
  final OrderModel? order;

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  final DeliveryCubit _cubit = getIt<DeliveryCubit>();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.start(widget.id, widget.order));
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _onCall(OrderModel order) async {
    final called = await _cubit.callCustomer(order);
    if (!called && mounted) {
      context.showToast(message: context.localizations.callFailed);
    }
  }

  Future<void> _onMessage(OrderModel order) async {
    final opened = await _cubit.messageCustomer(order);
    if (!opened && mounted) {
      context.showToast(message: context.localizations.whatsappFailed);
    }
  }

  Future<void> _onNavigate(OrderModel order) async {
    final opened = await _cubit.navigateTo(order);
    if (!opened && mounted) {
      context.showToast(message: context.localizations.mapsFailed);
    }
  }

  /// "ابدأ الملاحة": في الطريق first, then the maps app.
  Future<void> _onStart(OrderModel order) async {
    await _cubit.updateStatus(OrderStatus.onTheWay);
    if (_cubit.state.order?.status == OrderStatus.onTheWay) {
      await _onNavigate(order);
    }
  }

  /// "تم التسليم": Flow 05 (collection, proof photos, confirm).
  Future<void> _onDelivered(OrderModel order) async {
    await context.pushNamed(
      AppRoutes.handover.name,
      pathParameters: {'id': order.id},
      extra: order,
    );
  }

  Future<void> _onFailed() async {
    await showAppBottomSheet<void>(
      context: context,
      size: AppSheetSize.wrap,
      child: BlocProvider.value(
        value: _cubit,
        child: const DeliveryFailedSheet(),
      ),
    );
  }

  void _onUpdate(BuildContext context, DeliveryState state) {
    final order = state.order;
    if (state.updateStatus == AppStatus.failure) {
      context.showToast(
        message: state.isOffline
            ? context.localizations.noInternetConnection
            : context.localizations.deliveryUpdateFailed,
        iconAsset: state.isOffline ? Assets.vectorsIcWifiOff20 : null,
      );
    } else if (state.updateStatus == AppStatus.success &&
        order != null &&
        !order.status.isCurrent) {
      context
        ..showToast(
          message: order.status == OrderStatus.delivered
              ? context.localizations.deliveryDoneToast
              : context.localizations.deliveryFailedToast,
        )
        ..goNamed(AppRoutes.orders.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<DeliveryCubit, DeliveryState>(
        listenWhen: (previous, current) =>
            previous.updateStatus != current.updateStatus,
        listener: _onUpdate,
        builder: (context, state) {
          final order = state.order;

          if (order == null && state.status == AppStatus.failure) {
            return Scaffold(
              backgroundColor: context.colors.surfaceBg,
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppPageHeader(
                      title: context.localizations.deliveryLoadError,
                      onBack: () => context.pop(),
                    ),
                    Expanded(
                      child: AppLoadErrorView(
                        isOffline: state.isOffline,
                        onRetry: () => unawaited(_cubit.getDetails(widget.id)),
                        onContactSupport: () => context.showToast(
                          message: context.localizations.comingSoon,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: context.colors.surfaceBg,
            extendBody: true,
            body: DeliveryMap(
              customerName: order?.customerName ?? '',
              courier: state.courier,
              customer: order != null && order.hasLocation
                  ? (latitude: order.latitude, longitude: order.longitude)
                  : null,
              onBack: () => context.pop(),
            ),
            bottomNavigationBar: DeliveryPanel(
              children: order == null
                  ? const [DeliverySkeleton()]
                  : [
                      DeliveryHeading(
                        order: order,
                        distanceMeters: state.distanceMeters,
                        arrivedAt: state.arrivedAt,
                      ),
                      DeliveryCustomerCard(
                        order: order,
                        onCall: () => unawaited(_onCall(order)),
                        onMessage: () => unawaited(_onMessage(order)),
                      ),
                      DeliveryCollectCard(order: order),
                      DeliveryActions(
                        status: order.status,
                        pendingStatus: state.isUpdating
                            ? state.pendingStatus
                            : null,
                        onStart: () => unawaited(_onStart(order)),
                        onArrived: () =>
                            unawaited(_cubit.updateStatus(OrderStatus.arrived)),
                        onNavigate: () => unawaited(_onNavigate(order)),
                        onDelivered: () => unawaited(_onDelivered(order)),
                        onFailed: () => unawaited(_onFailed()),
                      ),
                    ],
            ),
          );
        },
      ),
    );
  }
}
