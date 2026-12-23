import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/location_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/frizeraj/location/LocationApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.frizeraj.location'),
  ),
)
enum NativeLocationStatus {
  found,
  permissionDenied,
  locationDisabled,
  unavailable,
}

class NativeLocation {
  NativeLocation({required this.status, this.latitude, this.longitude});

  final NativeLocationStatus status;
  final double? latitude;
  final double? longitude;
}

@HostApi()
abstract class LocationHostApi {
  @asyncCallback
  NativeLocation currentLocation();
}
