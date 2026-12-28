import '../../sites/domain/site.dart';

enum VerificationMethod {
  gps('GPS verified'),
  qr('QR verified');

  const VerificationMethod(this.label);
  final String label;
}

class Shift {
  const Shift({
    required this.id,
    required this.site,
    required this.start,
    required this.end,
    this.acknowledged = true,
    this.swapReference,
  });

  final String id;
  final Site site;
  final DateTime start;
  final DateTime end;
  final bool acknowledged;
  final String? swapReference;

  String get role => 'Lobby security';
  static const unpaidBreak = Duration(minutes: 30);
  Duration get plannedNet => end.difference(start) - unpaidBreak;

  Shift copyWith({bool? acknowledged, String? swapReference}) => Shift(
    id: id,
    site: site,
    start: start,
    end: end,
    acknowledged: acknowledged ?? this.acknowledged,
    swapReference: swapReference ?? this.swapReference,
  );
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.shift,
    required this.checkedInAt,
    required this.method,
    this.checkedOutAt,
    this.unpaidBreak = Duration.zero,
    this.needsReview = false,
  });

  final Shift shift;
  final DateTime checkedInAt;
  final DateTime? checkedOutAt;
  final VerificationMethod method;
  final Duration unpaidBreak;
  final bool needsReview;

  bool get isOpen => checkedOutAt == null;

  Duration grossAt(DateTime now) =>
      (checkedOutAt ?? now).difference(checkedInAt);

  Duration get net => grossAt(checkedInAt) - unpaidBreak;
}
