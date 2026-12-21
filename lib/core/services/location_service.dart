import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

/// Device location, wrapped around `geolocator` so cubits can be tested
/// with a fake. Permission is requested during onboarding
/// (`PermissionService`), so this only reads the position.
@lazySingleton
class LocationService {
  /// How old the cached fix may be when a fresh one fails.
  static const Duration maxLastKnownAge = Duration(minutes: 2);

  /// Current position, or null when location is off, denied, or no fix
  /// comes.
  ///
  /// iOS often fails the first request with `kCLErrorLocationUnknown`
  /// (error 0) while it has no fix yet (indoors, just after launch), and
  /// always on the Simulator with no simulated location. So a failed fix
  /// falls back to the last known position when it's under
  /// [maxLastKnownAge], then tries once more.
  Future<({double latitude, double longitude})?> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
    } on Exception {
      return null;
    }
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            timeLimit: Duration(seconds: 15),
          ),
        );
        return (latitude: position.latitude, longitude: position.longitude);
      } on Exception {
        try {
          final last = await Geolocator.getLastKnownPosition();
          if (last != null &&
              DateTime.now().difference(last.timestamp) < maxLastKnownAge) {
            return (latitude: last.latitude, longitude: last.longitude);
          }
        } on Exception {
          // No cached fix either: try again, or give up.
        }
        if (attempt == 0) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
    }
    return null;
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
