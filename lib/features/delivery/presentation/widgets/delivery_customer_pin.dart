import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_svg_icon.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_shadows.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// The customer on the map (Figma `Courier/Map` "Customer Pin" +
/// "Destination Label"): the name in a pill above a dark pin. The pin's
/// bottom sits on the point (`Marker.alignment: Alignment.topCenter`).
class DeliveryCustomerPin extends StatelessWidget {
  const DeliveryCustomerPin({required this.name, super.key});

  final String name;

  /// Marker box (fixed pixels): room for a long name above the pin.
  static const double width = 180;
  static const double height = 72;
  static const double _pin = 40;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 4,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surfaceCard,
            borderRadius: AppRadius.rfull,
            boxShadow: AppShadow.mapLabel,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: AppText(
              name,
              style: context.typography.subtitleXS,
              color: context.colors.textTitle,
              maxLines: 1,
            ),
          ),
        ),
        Container(
          width: _pin,
          height: _pin,
          decoration: BoxDecoration(
            color: context.colors.brandPrimary,
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.surfaceCard, width: 3),
          ),
          alignment: Alignment.center,
          child: AppSvgIcon(
            Assets.vectorsIcLocation20,
            size: 20,
            color: context.colors.surfaceCard,
          ),
        ),
      ],
    );
  }
}
