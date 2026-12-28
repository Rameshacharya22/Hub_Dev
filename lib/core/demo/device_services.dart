import 'dart:math' as math;

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// Great-circle distance using the haversine formula.
  double distanceTo(GeoPoint other) {
    const earthRadius = 6371000.0;
    double rad(double degrees) => degrees * math.pi / 180;
    final dLat = rad(other.latitude - latitude);
    final dLon = rad(other.longitude - longitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(latitude)) *
            math.cos(rad(other.latitude)) *
            math.pow(math.sin(dLon / 2), 2);
    return earthRadius * 2 * math.asin(math.sqrt(a));
  }

  @override
  String toString() =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
}

class LocationReading {
  const LocationReading(this.point, {required this.accuracyMetres});

  final GeoPoint point;
  final int accuracyMetres;
}

/// What the app needs from the phone.
abstract interface class DeviceServices {
  DateTime get now;
  bool get isOnline;

  /// Null when location access is off.
  Future<LocationReading?> readLocation();

  /// [codeOnSite] is only used by the demo, which has no camera.
  Future<String> scanCode({required String codeOnSite});
}
