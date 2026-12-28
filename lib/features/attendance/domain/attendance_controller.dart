import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';
import '../../../core/format.dart';
import '../../sites/domain/site.dart';
import '../data/demo_shifts.dart';
import 'check_in_rules.dart';
import 'shift.dart';

enum OfferStatus { open, accepted, declined }

class AttendanceController extends ChangeNotifier {
  AttendanceController(this._device);

  final DeviceServices _device;
  final List<Shift> _shifts = demoShifts();
  final List<AttendanceRecord> _history = demoHistory();
  final Shift offer = demoOffer();
  final DateTime offerDeadline = DateTime(2026, 11, 26, 16);

  AttendanceRecord? _today;
  OfferStatus _offerStatus = OfferStatus.open;
  int _nextSwap = 1038;

  List<Shift> get shifts => List.unmodifiable(_shifts);
  AttendanceRecord? get today => _today;
  bool get isOnShift => _today?.isOpen ?? false;
  OfferStatus get offerStatus => _offerStatus;

  List<AttendanceRecord> get history => [?_today, ..._history];

  Shift shiftById(String id) => _shifts.firstWhere((s) => s.id == id);

  Shift? get todaysShift =>
      _shifts.where((s) => isSameDay(s.start, _device.now)).firstOrNull;

  Shift? get nextShift =>
      _shifts.where((s) => dateOnly(s.start).isAfter(_device.now)).firstOrNull;

  Future<CheckInProblem?> checkInWithGps(Shift shift) async {
    if (_today != null) return CheckInProblem.alreadyRecorded;
    final reading = await _device.readLocation();
    final problem = validateGpsCheckIn(
      shift: shift,
      now: _device.now,
      online: _device.isOnline,
      reading: reading,
    );
    if (problem == null) _start(shift, VerificationMethod.gps);
    return problem;
  }

  Future<CheckInProblem?> checkInWithQr(Shift shift) async {
    if (_today != null) return CheckInProblem.alreadyRecorded;
    final code = await _device.scanCode(codeOnSite: shift.site.qrCode);
    final problem = validateQrCheckIn(
      shift: shift,
      now: _device.now,
      online: _device.isOnline,
      code: code,
    );
    if (problem == null) _start(shift, VerificationMethod.qr);
    return problem;
  }

  void _start(Shift shift, VerificationMethod method) {
    _today = AttendanceRecord(
      shift: shift,
      checkedInAt: _device.now,
      method: method,
    );
    notifyListeners();
  }

  /// Returns false and keeps the guard on shift when offline or when the
  /// break is longer than the time worked.
  Future<bool> checkOut(Duration unpaidBreak) async {
    final reading = await _device.readLocation();
    final record = _today;
    final now = _device.now;
    if (record == null || !record.isOpen || !_device.isOnline) return false;
    if (validateBreak(unpaidBreak, record.grossAt(now)) != null) return false;
    _today = AttendanceRecord(
      shift: record.shift,
      checkedInAt: record.checkedInAt,
      checkedOutAt: now,
      method: record.method,
      unpaidBreak: unpaidBreak,
      needsReview:
          reading == null ||
          reading.point.distanceTo(record.shift.site.point) >
              Site.checkInRadiusMetres,
    );
    notifyListeners();
    return true;
  }

  void _update(String id, Shift Function(Shift) change) {
    final index = _shifts.indexWhere((s) => s.id == id);
    _shifts[index] = change(_shifts[index]);
    notifyListeners();
  }

  void acknowledge(String id) =>
      _update(id, (s) => s.copyWith(acknowledged: true));

  /// An offer can only be answered once, before its deadline.
  void answerOffer({required bool accept}) {
    if (_offerStatus != OfferStatus.open ||
        _device.now.isAfter(offerDeadline)) {
      return;
    }
    _offerStatus = accept ? OfferStatus.accepted : OfferStatus.declined;
    if (accept) {
      _shifts
        ..add(offer)
        ..sort((a, b) => a.start.compareTo(b.start));
    }
    notifyListeners();
  }

  /// The original shift stays assigned until a supervisor approves the swap.
  String requestSwap(String id) {
    final reference = 'SWP-${_nextSwap++}';
    _update(id, (s) => s.copyWith(swapReference: reference));
    return reference;
  }
}
