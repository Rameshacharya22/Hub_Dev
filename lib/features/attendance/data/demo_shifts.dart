import '../../sites/data/demo_sites.dart';
import '../domain/shift.dart';

Shift _shift(int month, int day, {bool acknowledged = true}) => Shift(
  id: 'SH-$month-$day',
  site: darlingPark,
  start: DateTime(2026, month, day, 7),
  end: DateTime(2026, month, day, 19),
  acknowledged: acknowledged,
);

List<Shift> demoShifts() => [
  _shift(11, 23),
  _shift(11, 24, acknowledged: false),
  _shift(11, 26),
  _shift(11, 27),
  _shift(12, 1, acknowledged: false),
  _shift(12, 3),
];

Shift demoOffer() => _shift(11, 28);

AttendanceRecord _record(int day, {int extraMinutes = 0}) {
  final shift = _shift(11, day);
  return AttendanceRecord(
    shift: shift,
    checkedInAt: shift.start,
    checkedOutAt: shift.end.add(Duration(minutes: extraMinutes)),
    method: VerificationMethod.gps,
    unpaidBreak: Shift.unpaidBreak,
    needsReview: extraMinutes > 0,
  );
}

List<AttendanceRecord> demoHistory() => [
  _record(21),
  _record(20, extraMinutes: 30),
  _record(19),
  _record(17),
  _record(16),
];
