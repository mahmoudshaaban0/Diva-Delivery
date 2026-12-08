import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_circle_icon_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_courier_marker.dart';
import 'package:limitless_code_template/features/delivery/presentation/widgets/delivery_customer_pin.dart';

/// Figma `Courier/Map`: the courier and the customer only, no route (the
/// route is in Google / Apple Maps), with "Back" and "Recenter" on top.
///
/// Tiles: `Env.mapTileUrl` (`flutter_map`, OpenStreetMap by default). Put
/// it in a `Scaffold(extendBody: true)` under the panel: the camera keeps
/// both points clear of the panel (its height is the bottom padding).
class DeliveryMap extends StatefulWidget {
  const DeliveryMap({
    required this.customerName,
    required this.onBack,
    this.courier,
    this.customer,
    super.key,
  });

  final String customerName;
  final VoidCallback onBack;

  /// Null until located.
  final MapPoint? courier;

  /// Null while the server doesn't send the customer's coordinates.
  final MapPoint? customer;

  /// Saudi Arabia, until there is a point to show.
  static const LatLng _initialCenter = LatLng(23.8859, 45.0792);

  @override
  State<DeliveryMap> createState() => _DeliveryMapState();
}

class _DeliveryMapState extends State<DeliveryMap> {
  final MapController _controller = MapController();
  bool _ready = false;

  /// Fitted once by itself; "Recenter" fits again.
  bool _fitted = false;

  @override
  void didUpdateWidget(DeliveryMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_fitted) _fit();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _fit() {
    final points = [
      for (final point in [widget.courier, widget.customer])
        if (point != null) LatLng(point.latitude, point.longitude),
    ];
    if (!_ready || points.isEmpty) return;
    final insets = MediaQuery.paddingOf(context);
    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: EdgeInsets.fromLTRB(
          64,
          insets.top + 96,
          64,
          insets.bottom + 48,
        ),
        maxZoom: 16,
      ),
    );
    _fitted = true;
  }

  @override
  Widget build(BuildContext context) {
    final courier = widget.courier;
    final customer = widget.customer;

    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: DeliveryMap._initialCenter,
            initialZoom: 5,
            backgroundColor: context.colors.brandPrimaryTint,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onMapReady: () {
              _ready = true;
              _fit();
            },
          ),
          children: [
            TileLayer(
              urlTemplate: Env.mapTileUrl,
              userAgentPackageName: 'com.roseholding.divacourier',
            ),
            MarkerLayer(
              markers: [
                if (customer != null)
                  Marker(
                    point: LatLng(customer.latitude, customer.longitude),
                    width: DeliveryCustomerPin.width,
                    height: DeliveryCustomerPin.height,
                    alignment: Alignment.topCenter,
                    child: DeliveryCustomerPin(name: widget.customerName),
                  ),
                if (courier != null)
                  Marker(
                    point: LatLng(courier.latitude, courier.longitude),
                    width: DeliveryCourierMarker.size,
                    height: DeliveryCourierMarker.size,
                    child: const DeliveryCourierMarker(),
                  ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              child: SimpleAttributionLayer.singleLink(
                text: '© OpenStreetMap contributors',
                backgroundColor: context.colors.surfaceCard.withValues(
                  alpha: 0.8,
                ),
                foregroundColor: context.colors.textCaption,
                alignment: AlignmentDirectional.bottomEnd.resolve(
                  Directionality.of(context),
                ),
              ),
            ),
          ],
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: AppInsets.only(start: 20, end: 20, top: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppCircleIconButton(
                  variant: AppCircleIconButtonVariant.surface,
                  tooltip: context.localizations.back,
                  onPressed: widget.onBack,
                  icon: AppSvgIcon(
                    Assets.vectorsIcArrowRight22,
                    size: 22,
                    flipInLtr: true,
                    color: context.colors.textTitle,
                  ),
                ),
                AppCircleIconButton(
                  variant: AppCircleIconButtonVariant.surface,
                  tooltip: context.localizations.recenterMap,
                  onPressed: courier == null && customer == null
                      ? null
                      : () {
                          _fitted = false;
                          _fit();
                        },
                  icon: AppSvgIcon(
                    Assets.vectorsIcLocation22,
                    size: 22,
                    color: context.colors.textTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
