import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_vector_image.dart';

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
