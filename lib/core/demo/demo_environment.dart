import 'package:flutter/foundation.dart';

import 'device_services.dart';

enum DemoLocation {
  atSite('At Darling Park'),
  away('Away from site'),
  off('Location off');

  const DemoLocation(this.label);
  final String label;
}

enum DemoQr {
  matching('Correct code'),
  wrong('Wrong code');

  const DemoQr(this.label);
  final String label;
}

/// Stands in for the clock, GPS, camera and network in this front-end demo.
///
/// Screens and rules only see [DeviceServices], so a real implementation can
/// replace this class without changing them.
class DemoEnvironment extends ChangeNotifier implements DeviceServices {
  static final DateTime startOfDemo = DateTime(2026, 11, 23, 6, 56);

  DateTime _base = startOfDemo;
  final Stopwatch _elapsed = Stopwatch()..start();

  DemoLocation _location = DemoLocation.atSite;
  DemoQr _qr = DemoQr.matching;
  bool _online = true;

  DemoLocation get location => _location;
  DemoQr get qr => _qr;

  set location(DemoLocation value) {
    _location = value;
    notifyListeners();
  }

  set qr(DemoQr value) {
    _qr = value;
    notifyListeners();
  }

  set isOnline(bool value) {
    _online = value;
    notifyListeners();
  }

  void moveClockTo(DateTime time) {
    if (time.isBefore(now)) return;
    _base = time;
    _elapsed.reset();
    notifyListeners();
  }

  @override
  DateTime get now => _base.add(_elapsed.elapsed);

  @override
  bool get isOnline => _online;

  @override
  Future<LocationReading?> readLocation() async => switch (_location) {
    DemoLocation.atSite => const LocationReading(
      GeoPoint(-33.8725, 151.2024),
      accuracyMetres: 12,
    ),
    DemoLocation.away => const LocationReading(
      GeoPoint(-33.8732, 151.2069),
      accuracyMetres: 15,
    ),
    DemoLocation.off => null,
  };

  @override
  Future<String> scanCode({required String codeOnSite}) async => switch (_qr) {
    DemoQr.matching => codeOnSite,
    DemoQr.wrong => 'HUB:UNKNOWN',
  };
}
