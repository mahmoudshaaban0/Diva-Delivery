import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/atoms/app_vector_image.dart';
import 'package:flutter/material.dart';

/// The courier on the map (Figma `Courier/Map` "You Halo" + "You"). Fixed
/// pixel size, like the design.
class DeliveryCourierMarker extends StatelessWidget {
  const DeliveryCourierMarker({super.key});

  static const double size = 48;

  @override
  Widget build(BuildContext context) {
    return const Stack(
      alignment: Alignment.center,
      children: [
        AppVectorImage(Assets.vectorsMapYouHalo, width: size, height: size),
        AppVectorImage(Assets.vectorsMapYou, width: 20, height: 20),
      ],
    );
  }
}
