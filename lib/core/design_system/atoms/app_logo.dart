import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:flutter/material.dart';

/// The "Diva Driver" logo (`assets/rasters/brand_logo.png`, rendered from the
/// brand's vector PDF).
///
/// The artwork is a single-color mask, tinted with [color] so it works on
/// both the dark splash and light screens. [size] is the logo's width; the
/// height follows the artwork's aspect ratio.
class AppLogo extends StatelessWidget {
  const AppLogo({required this.size, required this.color, super.key});

  /// Splash hero size. Matches the native splash logo (~200 logical px) so
  /// the handoff from the native splash doesn't jump.
  const AppLogo.hero({required this.color, super.key}) : size = 200;

  /// Header size used on the login screen.
  const AppLogo.small({required this.color, super.key}) : size = 96;

  final double size;
  final Color color;

  /// Width / height of the cropped artwork.
  static const _aspectRatio = 2.1955;

  @override
  Widget build(BuildContext context) {
    final width = size.r;
    return Image.asset(
      Assets.rastersBrandLogo,
      width: width,
      height: width / _aspectRatio,
      color: color,
      excludeFromSemantics: true,
    );
  }
}
