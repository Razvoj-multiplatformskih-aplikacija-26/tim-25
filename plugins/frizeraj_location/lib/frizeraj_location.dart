import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'src/location_api.g.dart';

final class DeviceSalonLocation implements SalonLocation {
  const DeviceSalonLocation();

  @override
  Future<LocationResult> currentLocation() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return LocationFailure.unsupported;
    }
    try {
      final result = await LocationHostApi().currentLocation();
      return switch (result.status) {
        NativeLocationStatus.found => switch (GeoPoint.fromCoordinates(
          result.latitude,
          result.longitude,
        )) {
          final point? => LocationFound(point),
          null => LocationFailure.unavailable,
        },
        NativeLocationStatus.permissionDenied =>
          LocationFailure.permissionDenied,
        NativeLocationStatus.locationDisabled =>
          LocationFailure.locationDisabled,
        NativeLocationStatus.unavailable => LocationFailure.unavailable,
      };
    } on MissingPluginException {
      return LocationFailure.unsupported;
    } on PlatformException catch (error) {
      return error.code == 'channel-error'
          ? LocationFailure.unsupported
          : LocationFailure.unavailable;
    }
  }
}
