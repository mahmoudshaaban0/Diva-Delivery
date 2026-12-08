import 'package:flutter/material.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_radius.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_shadows.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';

/// Figma `Courier/Icon Button` styles.
enum AppCircleIconButtonVariant {
  /// Soft gray fill (top bars, "message").
  tint,

  /// Card color with a shadow, floating over the map.
  surface,

  /// Soft green fill ("call" on the delivery panel).
  green,
}

/// 44×44 round icon button (Figma `Courier/Icon Button`: top-bar "Back" /
/// "Support", map "Back" / "Recenter", panel "Call" / "Message").
///
/// The size is a fixed touch target, so it isn't scaled. Disabled
/// (`onPressed: null`) fades to 40%.
class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.variant = AppCircleIconButtonVariant.tint,
    super.key,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final AppCircleIconButtonVariant variant;

  static const double dimension = 44;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: variant == AppCircleIconButtonVariant.surface
                ? AppShadow.mapButton
                : null,
          ),
          child: Material(
            color: switch (variant) {
              AppCircleIconButtonVariant.tint =>
                context.colors.brandPrimaryTint,
              AppCircleIconButtonVariant.surface => context.colors.surfaceCard,
              AppCircleIconButtonVariant.green => context.colors.systemGreenBg,
            },
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.rfull),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: dimension,
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(color: context.colors.textTitle),
                    child: icon,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
