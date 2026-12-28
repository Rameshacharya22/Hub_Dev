import '../../../core/demo/device_services.dart';

class Site {
  const Site({
    required this.code,
    required this.name,
    required this.address,
    required this.point,
    required this.email,
    this.isPrimary = false,
    this.instructions = '',
  });

  final String code;
  final String name;
  final String address;
  final GeoPoint point;
  final String email;
  final bool isPrimary;
  final String instructions;

  String get label => '$name · $code';

  /// Text stored in the QR code posted at the site entrance.
  String get qrCode => 'HUB:SITE:$code';

  static const checkInRadiusMetres = 150;
}
