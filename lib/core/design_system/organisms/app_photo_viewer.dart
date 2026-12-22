import 'package:diva_driver/core/design_system/atoms/app_circle_icon_button.dart';
import 'package:diva_driver/core/design_system/atoms/app_network_image.dart';
import 'package:diva_driver/core/design_system/atoms/app_text.dart';
import 'package:diva_driver/core/design_system/tokens/app_insets.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

/// Opens [url] full screen in an [AppPhotoViewer] (fades in, or appears at
/// once with "reduce motion").
Future<void> showAppPhotoViewer(
  BuildContext context, {
  required String url,
  String? caption,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      reverseTransitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 160),
      pageBuilder: (context, animation, secondaryAnimation) =>
          AppPhotoViewer(url: url, caption: caption),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// A full-screen photo on a dark backdrop: pinch or double-tap to zoom,
/// close button at the top start, optional caption at the bottom.
/// Open it with [showAppPhotoViewer].
class AppPhotoViewer extends StatefulWidget {
  const AppPhotoViewer({required this.url, this.caption, super.key});

  final String url;
  final String? caption;

  @override
  State<AppPhotoViewer> createState() => _AppPhotoViewerState();
}

class _AppPhotoViewerState extends State<AppPhotoViewer> {
  final _transform = TransformationController();
  TapDownDetails? _doubleTap;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  /// Double tap zooms ×2.5 around the tapped point, or back to fit.
  void _onDoubleTap() {
    final position = _doubleTap?.localPosition;
    if (position == null) return;
    if (_transform.value.getMaxScaleOnAxis() > 1) {
      _transform.value = Matrix4.identity();
      return;
    }
    const scale = 2.5;
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        -position.dx * (scale - 1),
        -position.dy * (scale - 1),
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final caption = widget.caption;

    return Scaffold(
      backgroundColor: context.colors.surfaceScrim,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onDoubleTapDown: (details) => _doubleTap = details,
              onDoubleTap: _onDoubleTap,
              child: InteractiveViewer(
                transformationController: _transform,
                maxScale: 5,
                child: Center(
                  child: AppNetworkImage(widget.url, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: AppInsets.all(12),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: AppCircleIconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: context.localizations.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
          if (caption != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: AppInsets.all(20),
                  child: AppText(
                    caption,
                    style: context.typography.bodyM,
                    color: context.colors.textAlwaysWhite,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
