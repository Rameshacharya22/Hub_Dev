import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';
import '../../reports/domain/reports_controller.dart';

enum SosStage { idle, active, acknowledged, resolved }

/// Demo of the SOS steps. It never contacts anyone.
class SosController extends ChangeNotifier {
  SosController(this._device, this._reports);

  final DeviceServices _device;
  final ReportsController _reports;

  SosStage _stage = SosStage.idle;
  DateTime? _raisedAt;
  DateTime? _changedAt;
  String? _incidentReference;

  SosStage get stage => _stage;
  DateTime? get changedAt => _changedAt;
  String? get incidentReference => _incidentReference;

  Duration get elapsed =>
      _raisedAt == null ? Duration.zero : _device.now.difference(_raisedAt!);

  void _moveTo(SosStage from, SosStage to) {
    if (_stage != from) return;
    _stage = to;
    _changedAt = _device.now;
    notifyListeners();
  }

  void raise() {
    if (_stage == SosStage.active || _stage == SosStage.acknowledged) return;
    _raisedAt = _device.now;
    _incidentReference = null;
    _stage = SosStage.idle;
    _moveTo(SosStage.idle, SosStage.active);
  }

  void simulateAcknowledgement() =>
      _moveTo(SosStage.active, SosStage.acknowledged);

  void simulateResolution() {
    if (_stage != SosStage.acknowledged) return;
    _incidentReference = _reports.addSosIncident(_raisedAt!).reference;
    _moveTo(SosStage.acknowledged, SosStage.resolved);
  }
}
