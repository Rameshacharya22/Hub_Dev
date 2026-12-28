import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';

enum MissedReason {
  accessBlocked('Access blocked'),
  qrDamaged('QR damaged');

  const MissedReason(this.label);
  final String label;
}

class Checkpoint {
  const Checkpoint(this.name, this.hint, this.code);

  final String name;
  final String hint;
  final String code;
}

/// Either a scan time or the reason the checkpoint was missed.
class CheckpointResult {
  const CheckpointResult.scanned(DateTime this.scannedAt) : reason = null;
  const CheckpointResult.missed(MissedReason this.reason) : scannedAt = null;

  final DateTime? scannedAt;
  final MissedReason? reason;
}

class PatrolController extends ChangeNotifier {
  PatrolController(this._device);

  static const routeName = 'Evening perimeter';
  static const checkpoints = [
    Checkpoint(
      'Main entrance',
      'Use the code posted beside the main entrance.',
      'HUB:CP:SYD004-01',
    ),
    Checkpoint(
      'Loading dock',
      'Use the code on the loading dock entry sign.',
      'HUB:CP:SYD004-02',
    ),
    Checkpoint(
      'Car park exit',
      'Use the code next to the exit pedestrian gate.',
      'HUB:CP:SYD004-03',
    ),
  ];

  final DeviceServices _device;
  final List<CheckpointResult> _results = [];
  bool _active = false;
  int _number = 2040;

  List<CheckpointResult> get results => List.unmodifiable(_results);
  bool get isActive => _active;
  bool get isComplete => _results.length == checkpoints.length;
  int get missedCount => _results.where((r) => r.reason != null).length;

  /// The checkpoint to scan next. Checkpoints are recorded in order.
  int get currentIndex => _results.length;
  Checkpoint get current => checkpoints[currentIndex];

  /// Only set once every checkpoint has a result.
  String? get reference => isComplete ? 'PTR-$_number' : null;

  void start() {
    _results.clear();
    _active = true;
    _number++;
    notifyListeners();
  }

  /// Returns false when the code belongs somewhere else.
  Future<bool> scanCurrent() async {
    final checkpoint = current;
    final code = await _device.scanCode(codeOnSite: checkpoint.code);
    if (code != checkpoint.code) return false;
    _record(CheckpointResult.scanned(_device.now));
    return true;
  }

  void missCurrent(MissedReason reason) =>
      _record(CheckpointResult.missed(reason));

  void _record(CheckpointResult result) {
    if (!_active || isComplete) return;
    _results.add(result);
    if (isComplete) _active = false;
    notifyListeners();
  }
}
