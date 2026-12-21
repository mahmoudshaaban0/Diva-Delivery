import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

class AppHorizontalDivider extends StatelessWidget {
  const AppHorizontalDivider({super.key, this.thickness = 1});

  final double thickness;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: thickness,
      child: ColoredBox(color: context.colors.surfaceLine),
    );
  }
}
