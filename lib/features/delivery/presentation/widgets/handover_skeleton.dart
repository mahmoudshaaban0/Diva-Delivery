import 'package:diva_driver/core/design_system/atoms/app_skeleton.dart';
import 'package:diva_driver/core/design_system/atoms/app_skeleton_box.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/design_system/tokens/app_radius.dart';
import 'package:flutter/material.dart';

/// Loading layout for Flow 05 when it opens without the order: stepper,
/// due card and two option cards.
class HandoverSkeleton extends StatelessWidget {
  const HandoverSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20.h,
        children: [
          AppSkeletonBox(height: 60.h, borderRadius: AppRadius.r12),
          AppSkeletonBox(height: 76.h, borderRadius: AppRadius.r20),
          AppSkeletonBox(height: 80.h, borderRadius: AppRadius.r20),
          AppSkeletonBox(height: 80.h, borderRadius: AppRadius.r20),
        ],
      ),
    );
  }
}
