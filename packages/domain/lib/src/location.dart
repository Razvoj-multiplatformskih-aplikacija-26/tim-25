final class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static GeoPoint? fromCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return null;
    if (!latitude.isFinite || latitude.abs() > 90) return null;
    if (!longitude.isFinite || longitude.abs() > 180) return null;
    return GeoPoint(latitude, longitude);
  }
}

abstract interface class SalonLocation {
  Future<LocationResult> currentLocation();
}

sealed class LocationResult {
  const LocationResult();
}

final class LocationFound extends LocationResult {
  const LocationFound(this.point);

  final GeoPoint point;
}

enum LocationFailure implements LocationResult {
  permissionDenied,
  locationDisabled,
  unavailable,
  unsupported,
}

final class UnsupportedSalonLocation implements SalonLocation {
  const UnsupportedSalonLocation();

  @override
  Future<LocationResult> currentLocation() async => LocationFailure.unsupported;
}
