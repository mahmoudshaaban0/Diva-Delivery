import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

/// Device location, wrapped around `geolocator` so cubits can be tested
/// with a fake. Permission is requested during onboarding
/// (`PermissionService`), so this only reads the position.
@lazySingleton
class LocationService {
  /// Current position, or null when location is off, denied, or times out.
  Future<({double latitude, double longitude})?> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } on Exception {
      return null;
    }
  }

  /// The position while it changes (every [distanceFilter] meters). Errors
  /// (location off, permission denied) end in silence: the screen just
  /// keeps the last known position.
  Stream<({double latitude, double longitude})> watchPosition({
    int distanceFilter = 15,
  }) =>
      Geolocator.getPositionStream(
            locationSettings: LocationSettings(distanceFilter: distanceFilter),
          )
          .handleError((Object _) {})
          .map(
            (position) =>
                (latitude: position.latitude, longitude: position.longitude),
          );

  /// Straight-line distance in meters between two points.
  double distanceInMeters({
    required double fromLatitude,
    required double fromLongitude,
    required double toLatitude,
    required double toLongitude,
  }) => Geolocator.distanceBetween(
    fromLatitude,
    fromLongitude,
    toLatitude,
    toLongitude,
  );
}
