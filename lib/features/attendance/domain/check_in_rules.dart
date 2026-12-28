import '../../../core/demo/device_services.dart';
import '../../../core/format.dart';
import '../../sites/domain/site.dart';
import 'shift.dart';

enum CheckInProblem {
  notToday,
  alreadyRecorded,
  offline,
  locationOff,
  outsideRadius,
  wrongCode,
}

CheckInProblem? _checkShift(Shift shift, DateTime now, bool online) {
  if (!isSameDay(shift.start, now)) return CheckInProblem.notToday;
  if (!online) return CheckInProblem.offline;
  return null;
}

/// Returns null when attendance may be recorded from GPS.
CheckInProblem? validateGpsCheckIn({
  required Shift shift,
  required DateTime now,
  required bool online,
  required LocationReading? reading,
}) {
  final problem = _checkShift(shift, now, online);
  if (problem != null) return problem;
  if (reading == null) return CheckInProblem.locationOff;
  if (reading.point.distanceTo(shift.site.point) > Site.checkInRadiusMetres) {
    return CheckInProblem.outsideRadius;
  }
  return null;
}

/// Returns null when attendance may be recorded from the site QR code.
CheckInProblem? validateQrCheckIn({
  required Shift shift,
  required DateTime now,
  required bool online,
  required String code,
}) {
  final problem = _checkShift(shift, now, online);
  if (problem != null) return problem;
  return code == shift.site.qrCode ? null : CheckInProblem.wrongCode;
}

/// Returns an error message, or null when the break is valid.
String? validateBreak(Duration unpaidBreak, Duration gross) {
  if (unpaidBreak > gross) {
    return 'The break can’t be longer than the time worked.';
  }
  return null;
}
