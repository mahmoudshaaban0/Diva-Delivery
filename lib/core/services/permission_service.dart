import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

/// How much location access the courier gave the app.
enum LocationAccess {
  /// "While using the app".
  whileInUse,

  /// Not granted (denied, restricted or never asked).
  denied,
}

/// Device permissions the courier app needs, wrapped around
/// `permission_handler` so cubits can be tested with a fake.
@lazySingleton
class PermissionService {
  /// "While using the app" location, needed to start the day.
  Future<bool> isLocationGranted() async =>
      (await Permission.locationWhenInUse.status).isGranted;

  /// The current location access level (profile "Location permission" row).
  Future<LocationAccess> locationAccess() async {
    if ((await Permission.locationWhenInUse.status).isGranted) {
      return LocationAccess.whileInUse;
    }
    return LocationAccess.denied;
  }

  /// Asks for "while using the app" location. Returns true when granted.
  Future<bool> requestLocation() async =>
      (await Permission.locationWhenInUse.request()).isGranted;

  /// Camera and photo library (proof of delivery, call-log screenshots).
  Future<bool> isCameraAndPhotosGranted() async {
    final camera = await Permission.camera.status;
    final photos = await Permission.photos.status;
    return camera.isGranted && (photos.isGranted || photos.isLimited);
  }

  Future<void> requestCameraAndPhotos() async {
    await [Permission.camera, Permission.photos].request();
  }

  /// Asks for the camera alone (proof-of-delivery photos). Returns true
  /// when granted; false when denied, including "don't ask again", where
  /// only the settings can turn it back on.
  Future<bool> requestCamera() async =>
      (await Permission.camera.request()).isGranted;

  /// Opens this app's page in the system settings.
  Future<bool> openSettings() => openAppSettings();
}
