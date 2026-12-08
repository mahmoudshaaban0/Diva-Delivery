import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_shadows.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// The panel over the map (Figma Flow 04 "Panel"): grabber, then
/// [children] 16 apart, above the home indicator. Use it as the
/// `Scaffold.bottomNavigationBar` with `extendBody: true`.
class DeliveryPanel extends StatelessWidget {
  const DeliveryPanel({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: AppShadow.mapPanel,
      ),
      child: Padding(
        padding: AppInsets.only(
          start: 20,
          end: 20,
          top: 10,
          bottom: 12,
        ).add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16.h,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: context.colors.surfaceLine,
                  borderRadius: AppRadius.rfull,
                ),
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
