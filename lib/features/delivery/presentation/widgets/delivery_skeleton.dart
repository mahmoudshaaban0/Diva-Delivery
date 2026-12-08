import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_skeleton.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_skeleton_box.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';

/// Loading placeholder for the delivery panel (opened from a link, before
/// the order is known): heading, customer card, amount, button.
class DeliverySkeleton extends StatelessWidget {
  const DeliverySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16.h,
        children: [
          AppSkeletonBox(height: 14, width: 120.w),
          AppSkeletonBox(height: 28, width: 180.w),
          AppSkeletonBox(height: 70, borderRadius: AppRadius.r20),
          AppSkeletonBox(height: 64, borderRadius: AppRadius.r16),
          const AppSkeletonBox(height: 46, borderRadius: AppRadius.rfull),
        ],
      ),
    );
  }
}
