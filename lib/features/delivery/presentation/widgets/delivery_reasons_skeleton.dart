import 'package:diva_driver/core/design_system/atoms/app_skeleton.dart';
import 'package:diva_driver/core/design_system/atoms/app_skeleton_box.dart';
import 'package:diva_driver/core/design_system/molecules/app_radio_row.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/design_system/tokens/app_radius.dart';
import 'package:flutter/material.dart';

/// Loading placeholder for the "تعذّر التسليم" reasons: four radio-row
/// pills.
class DeliveryReasonsSkeleton extends StatelessWidget {
  const DeliveryReasonsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: Column(
        spacing: 8.h,
        children: [
          for (var i = 0; i < 4; i++)
            const AppSkeletonBox(
              height: AppRadioRow.height,
              borderRadius: AppRadius.rfull,
            ),
        ],
      ),
    );
  }
}
