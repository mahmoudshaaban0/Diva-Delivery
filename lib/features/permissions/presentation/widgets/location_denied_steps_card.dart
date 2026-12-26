import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/molecules/app_benefit_row.dart';
import 'package:diva_driver/core/design_system/molecules/app_benefits_card.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

/// How to turn location on from settings (Figma "إذن الموقع · مرفوض").
class LocationDeniedStepsCard extends StatelessWidget {
  const LocationDeniedStepsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBenefitsCard(
      rows: [
        AppBenefitRow(
          iconAsset: Assets.vectorsIcSettings20,
          title: context.localizations.locationDeniedStepSettingsTitle,
          subtitle: context.localizations.locationDeniedStepSettingsSubtitle,
        ),
        AppBenefitRow(
          iconAsset: Assets.vectorsIcLocation20,
          title: context.localizations.locationDeniedStepAppTitle,
          subtitle: context.localizations.locationDeniedStepAppSubtitle,
        ),
        AppBenefitRow(
          iconAsset: Assets.vectorsIcClock20,
          title: context.localizations.locationDeniedStepWhileInUseTitle,
          subtitle: context.localizations.locationDeniedStepWhileInUseSubtitle,
        ),
      ],
    );
  }
}
