import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// Where to take a photo from.
enum ImagePickSource { camera, gallery }

/// Takes a photo with the camera or picks one from the gallery (wraps
/// `image_picker`, so cubits can be tested with a fake). The plugin asks for
/// the camera / photo permission itself, using the usage strings in
/// `Info.plist` on iOS.
///
/// Debug builds only: when the device has no camera (the iOS simulator),
/// the camera returns a generated dummy photo instead of failing, so the
/// proof-of-delivery and upload APIs can be tested.
@lazySingleton
class ImagePickerService {
  ImagePickerService() : _picker = ImagePicker();

  final ImagePicker _picker;

  /// Counts the dummy photos, so each one gets its own color and name.
  int _dummyCount = 0;

  /// Max edge of the saved image; enough for an avatar and keeps the
  /// upload small.
  static const double _maxDimension = 1024;

  /// Returns the picked file's path, or null when the courier cancels.
  /// The camera opens on the front lens (avatar) unless [rearCamera]
  /// (proof-of-delivery photos).
  Future<String?> pick(
    ImagePickSource source, {
    bool rearCamera = false,
  }) async {
    try {
      final file = await _picker.pickImage(
        source: switch (source) {
          ImagePickSource.camera => ImageSource.camera,
          ImagePickSource.gallery => ImageSource.gallery,
        },
        maxWidth: _maxDimension,
        maxHeight: _maxDimension,
        imageQuality: 85,
        preferredCameraDevice: rearCamera
            ? CameraDevice.rear
            : CameraDevice.front,
      );
      return file?.path;
    } on PlatformException catch (error) {
      if (!kDebugMode ||
          source != ImagePickSource.camera ||
          error.code != 'no_available_camera') {
        rethrow;
      }
      return await _dummyPhoto();
    }
  }

  /// DEBUG ONLY: draws a 640×480 PNG ("DUMMY PHOTO #n" on a solid color)
  /// into the temp folder and returns its path.
  Future<String> _dummyPhoto() async {
    _dummyCount++;
    const colors = [
      Color(0xFFC0392B),
      Color(0xFF27AE60),
      Color(0xFF2980B9),
      Color(0xFF8E44AD),
      Color(0xFFD35400),
    ];
    const size = Size(640, 480);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = colors[_dummyCount % colors.length],
      );
    final text = TextPainter(
      text: TextSpan(
        text: 'DUMMY PHOTO #$_dummyCount',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 44,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    text.paint(
      canvas,
      Offset((size.width - text.width) / 2, (size.height - text.height) / 2),
    );
    text.dispose();
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final file = File(
      '${Directory.systemTemp.path}/dummy_photo_'
      '${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    return file.path;
  }
}
