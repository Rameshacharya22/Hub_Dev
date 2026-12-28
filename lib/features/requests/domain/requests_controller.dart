import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';
import '../../../core/format.dart';

enum RequestType {
  leave('Leave', 'LV'),
  additionalHours('Additional hours', 'REQ'),
  general('General enquiry', 'REQ'),
  profile('Profile contact update', 'REQ');

  const RequestType(this.label, this.prefix);
  final String label;
  final String prefix;
}

enum RequestStatus {
  pending('Pending'),
  approved('Approved'),
  declined('Declined'),
  withdrawn('Withdrawn');

  const RequestStatus(this.label);
  final String label;
}

class WorkRequest {
  WorkRequest({
    required this.reference,
    required this.type,
    required this.title,
    required this.submittedAt,
    required this.from,
    required this.to,
    required this.reason,
    this.days = 0,
    this.status = RequestStatus.pending,
  });

  final String reference;
  final RequestType type;
  final String title;
  final DateTime submittedAt;
  final DateTime from;
  final DateTime to;
  final String reason;
  final int days;
  RequestStatus status;

  String get period => switch (type) {
    RequestType.leave =>
      isSameDay(from, to)
          ? formatDate(from)
          : '${formatShortDate(from)} - ${formatDate(to)}',
    RequestType.additionalHours =>
      '${formatDate(from)} · ${formatRange(from, to)}',
    _ => 'Darling Park · SYD004',
  };
}

/// Monday to Friday days from [from] to [to], including both.
int workingDays(DateTime from, DateTime to) {
  var count = 0;
  for (
    var day = dateOnly(from);
    !day.isAfter(dateOnly(to));
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (day.weekday <= DateTime.friday) count++;
  }
  return count;
}

class RequestsController extends ChangeNotifier {
  RequestsController(this._device);

  static const availableLeaveDays = 11.5;

  final DeviceServices _device;
  int _next = 165;

  final List<WorkRequest> _requests = [
    WorkRequest(
      reference: 'REQ-0164',
      type: RequestType.additionalHours,
      title: 'Additional hours · 30 min',
      submittedAt: DateTime(2026, 11, 22, 19, 5),
      from: DateTime(2026, 11, 20, 19),
      to: DateTime(2026, 11, 20, 19, 30),
      reason:
          'Stayed until 19:30 to complete the reception handover with the '
          'relief guard.',
    ),
    WorkRequest(
      reference: 'LV-0094',
      type: RequestType.leave,
      title: 'Annual leave',
      submittedAt: DateTime(2026, 11, 22, 18, 10),
      from: DateTime(2026, 12, 8),
      to: DateTime(2026, 12, 10),
      days: 3,
      reason: 'Family commitment.',
    ),
    WorkRequest(
      reference: 'REQ-0161',
      type: RequestType.profile,
      title: 'Profile contact update',
      submittedAt: DateTime(2026, 11, 21, 15, 20),
      from: DateTime(2026, 11, 21),
      to: DateTime(2026, 11, 21),
      reason: 'Add an alternate phone number.',
    ),
    WorkRequest(
      reference: 'LV-0076',
      type: RequestType.leave,
      title: 'Annual leave',
      submittedAt: DateTime(2026, 10, 20, 9),
      from: DateTime(2026, 11, 2),
      to: DateTime(2026, 11, 3),
      days: 2,
      reason: 'Personal time.',
      status: RequestStatus.approved,
    ),
    WorkRequest(
      reference: 'LV-0068',
      type: RequestType.leave,
      title: 'Annual leave',
      submittedAt: DateTime(2026, 10, 10, 9),
      from: DateTime(2026, 10, 16),
      to: DateTime(2026, 10, 16),
      days: 1,
      reason: 'Personal time.',
      status: RequestStatus.declined,
    ),
  ];

  List<WorkRequest> get requests => List.unmodifiable(_requests);
  List<WorkRequest> get leave =>
      _requests.where((r) => r.type == RequestType.leave).toList();

  int get pendingLeaveDays => leave
      .where((r) => r.status == RequestStatus.pending)
      .fold(0, (sum, r) => sum + r.days);

  WorkRequest byReference(String reference) =>
      _requests.firstWhere((r) => r.reference == reference);

  bool _overlapsActive(RequestType type, DateTime from, DateTime to) =>
      _requests.any(
        (r) =>
            r.type == type &&
            (r.status == RequestStatus.pending ||
                r.status == RequestStatus.approved) &&
            !from.isAfter(r.to) &&
            !to.isBefore(r.from),
      );

  String? validateLeave(DateTime from, DateTime to) {
    if (to.isBefore(from)) return 'The end date is before the start date.';
    final days = workingDays(from, to);
    if (days == 0) return 'Choose at least one working day.';
    if (days > availableLeaveDays) {
      return 'You have $availableLeaveDays days available.';
    }
    if (_overlapsActive(RequestType.leave, from, to)) {
      return 'You already have leave requested for these dates.';
    }
    return null;
  }

  String? validateAdditionalHours(DateTime from, DateTime to) {
    if (!to.isAfter(from)) return 'The end time must be after the start time.';
    // Requests that only touch at the edges do not overlap.
    final start = from.add(const Duration(minutes: 1));
    final end = to.subtract(const Duration(minutes: 1));
    if (_overlapsActive(RequestType.additionalHours, start, end)) {
      return 'You already requested additional hours for this time.';
    }
    return null;
  }

  /// Returns null when offline, so nothing looks submitted when it is not.
  WorkRequest? submit({
    required RequestType type,
    required String title,
    required DateTime from,
    required DateTime to,
    required String reason,
    int days = 0,
  }) {
    if (!_device.isOnline) return null;
    final request = WorkRequest(
      reference: '${type.prefix}-0${_next++}',
      type: type,
      title: title,
      submittedAt: _device.now,
      from: from,
      to: to,
      reason: reason.trim(),
      days: days,
    );
    _requests.insert(0, request);
    notifyListeners();
    return request;
  }

  void withdraw(String reference) {
    final request = byReference(reference);
    if (request.status != RequestStatus.pending) return;
    request.status = RequestStatus.withdrawn;
    notifyListeners();
  }
}
