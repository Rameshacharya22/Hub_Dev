import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';
import '../../sites/data/demo_sites.dart';
import '../data/demo_reports.dart';
import 'report.dart';

class ReportsController extends ChangeNotifier {
  ReportsController(this._device);

  final DeviceServices _device;
  final List<Report> _reports = demoReports();
  final Map<ReportKind, ReportDraft> _drafts = {};
  final Map<ReportKind, int> _nextNumber = {
    ReportKind.incident: 1042,
    ReportKind.hazard: 2056,
  };

  List<Report> ofKind(ReportKind kind) =>
      _reports.where((r) => r.kind == kind).toList();

  Report byReference(String reference) =>
      _reports.firstWhere((r) => r.reference == reference);

  /// The unfinished report, so leaving the form never loses work.
  ReportDraft draftFor(ReportKind kind) => _drafts.putIfAbsent(
    kind,
    () => ReportDraft(kind: kind, observedAt: _device.now, site: darlingPark),
  );

  /// Returns the new report, or null when the draft is incomplete or the
  /// phone is offline. The draft is only cleared on success.
  Report? submit(ReportKind kind) {
    final draft = draftFor(kind);
    if (!_device.isOnline || draft.validate(_device.now).isNotEmpty) {
      return null;
    }
    final location = draft.location.trim();
    final report = _add(
      kind: kind,
      title: location.isEmpty
          ? draft.category!
          : '${draft.category!} · $location',
      draft: draft,
      firstUpdate: '${kind.title} reported',
    );
    _drafts.remove(kind);
    notifyListeners();
    return report;
  }

  Report addSosIncident(DateTime raisedAt) {
    final draft =
        ReportDraft(
            kind: ReportKind.incident,
            observedAt: raisedAt,
            site: darlingPark,
          )
          ..level = ReportLevel.high
          ..description =
              'An SOS alert was raised from the HUB app and closed by the '
              'duty supervisor.';
    final report = _add(
      kind: ReportKind.incident,
      title: 'SOS alert',
      draft: draft,
      firstUpdate: 'SOS raised',
    );
    notifyListeners();
    return report;
  }

  Report _add({
    required ReportKind kind,
    required String title,
    required ReportDraft draft,
    required String firstUpdate,
  }) {
    final number = _nextNumber[kind]!;
    _nextNumber[kind] = number + 1;
    final report = Report(
      kind: kind,
      reference: '${kind.prefix}-$number',
      title: title,
      site: draft.site!,
      location: draft.location.trim(),
      level: draft.level!,
      status: ReportStatus.submitted,
      observedAt: draft.observedAt,
      reportedBy: employeeName,
      assignedTo: supervisorName,
      description: draft.description.trim(),
      immediateAction: draft.immediateAction.trim(),
      photoName: draft.photoName,
      updates: [ReportUpdate(_device.now, employeeName, firstUpdate)],
    );
    _reports.insert(0, report);
    return report;
  }

  void addUpdate(String reference, String text) {
    byReference(reference).updates
        .add(ReportUpdate(_device.now, employeeName, text.trim()));
    notifyListeners();
  }
}
