import 'package:diva_driver/core/design_system/atoms/app_text.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/delivery/presentation/widgets/handover_photo_slot.dart';
import 'package:flutter/material.dart';

/// "تعذّر التسليم" proof: the door or place (required) and an extra photo
/// (optional), side by side. The server needs at least one photo.
class DeliveryFailedPhotos extends StatelessWidget {
  const DeliveryFailedPhotos({
    required this.photos,
    required this.onCapture,
    super.key,
  });

  /// Photo files by slot (0 = door or place, 1 = extra).
  final Map<int, String> photos;
  final ValueChanged<int> onCapture;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.h,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4.h,
          children: [
            AppText(
              context.localizations.deliveryFailedPhotosTitle,
              style: context.typography.subtitleS,
            ),
            AppText(
              context.localizations.deliveryFailedPhotosHint,
              style: context.typography.bodyXS,
              color: context.colors.textCaption,
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.w,
          children: [
            Expanded(
              child: HandoverPhotoSlot(
                label: context.localizations.deliveryFailedPhotoPlace,
                path: photos[0],
                onCapture: () => onCapture(0),
              ),
            ),
            Expanded(
              child: HandoverPhotoSlot(
                label: context.localizations.deliveryFailedPhotoExtra,
                path: photos[1],
                isRequired: false,
                onCapture: () => onCapture(1),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
