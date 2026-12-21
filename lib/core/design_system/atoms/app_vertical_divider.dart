import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

class AppVerticalDivider extends StatelessWidget {
  const AppVerticalDivider({super.key, this.height, this.thickness = 1});

  final double? height;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: thickness,
      height: height,
      child: ColoredBox(color: context.colors.surfaceLine),
    );
  }
}
