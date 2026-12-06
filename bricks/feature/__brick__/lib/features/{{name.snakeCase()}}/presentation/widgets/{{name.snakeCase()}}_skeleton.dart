import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_skeleton.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_skeleton_box.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';

/// Loading placeholder for {{name.titleCase()}}.
///
/// NOTE: mirror the real layout. Outlined cards go outside `AppSkeleton`
/// (shimmer only the bars inside them), or the shimmer fills the card.
class {{name.pascalCase()}}Skeleton extends StatelessWidget {
  const {{name.pascalCase()}}Skeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: AppInsets.only(start: 20, end: 20, top: 16, bottom: 24),
      child: AppSkeleton(
        child: Column(
          spacing: 12.h,
          children: [
            for (var i = 0; i < 3; i++)
              AppSkeletonBox(height: 120, borderRadius: AppRadius.r20),
          ],
        ),
      ),
    );
  }
}
