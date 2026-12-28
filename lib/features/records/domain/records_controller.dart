import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';
import '../../sites/data/demo_sites.dart';
import '../../sites/domain/site.dart';

class LogEntry {
  const LogEntry({
    required this.reference,
    required this.site,
    required this.at,
    required this.author,
    required this.category,
    required this.text,
  });

  final String reference;
  final Site site;
  final DateTime at;
  final String author;
  final String category;
  final String text;
}

class SiteForm {
  SiteForm({
    required this.title,
    required this.description,
    required this.checks,
    this.required = false,
  });

  final String title;
  final String description;
  final List<String> checks;
  final bool required;

  /// Draft answers, kept if the guard leaves the form.
  final Set<int> ticked = {};
  String notes = '';

  String? submissionReference;
  DateTime? submittedAt;
}

class SiteVisit {
  SiteVisit({
    required this.reference,
    required this.purpose,
    required this.scheduledAt,
    this.verifiedAt,
  });

  final String reference;
  final String purpose;
  final DateTime scheduledAt;
  DateTime? verifiedAt;
}

class RecordsController extends ChangeNotifier {
  RecordsController(this._device);

  static const logCategories = [
    'Access update',
    'Handover',
    'Delivery',
    'Site update',
    'Other',
  ];

  final DeviceServices _device;
  int _nextLog = 1046;
  int _nextSubmission = 427;

  final List<LogEntry> _logs = [
    LogEntry(
      reference: 'LOG-1045',
      site: westfieldSydney,
      at: DateTime(2026, 11, 23, 6, 30),
      author: supervisorName,
      category: 'Handover',
      text: 'Morning coverage confirmed. All rostered positions are covered.',
    ),
    LogEntry(
      reference: 'LOG-1044',
      site: portBotany,
      at: DateTime(2026, 11, 23, 6, 5),
      author: 'James Wilson',
      category: 'Delivery',
      text: 'Loading bay 3 alternate route in use.',
    ),
    LogEntry(
      reference: 'LOG-1041',
      site: darlingPark,
      at: DateTime(2026, 11, 22, 19, 20),
      author: 'Grace Turner',
      category: 'Site update',
      text: 'Reception briefing completed.',
    ),
  ];

  final List<SiteForm> forms = [
    SiteForm(
      title: 'Shift handover checklist',
      description: 'Complete for your shift · Due today 18:45',
      required: true,
      checks: const [
        'Previous shift notes reviewed',
        'Access changes briefed to team',
        'Outstanding actions acknowledged',
      ],
    ),
    SiteForm(
      title: 'Visitor access record',
      description: 'Capture access notes for a visitor.',
      checks: const ['Visitor identity checked', 'Host notified'],
    ),
  ];

  final List<SiteVisit> visits = [
    SiteVisit(
      reference: 'VST-0214',
      purpose: 'Reception',
      scheduledAt: DateTime(2026, 11, 23, 9),
    ),
    SiteVisit(
      reference: 'VST-0215',
      purpose: 'Site contact',
      scheduledAt: DateTime(2026, 11, 23, 15),
    ),
    SiteVisit(
      reference: 'VST-0211',
      purpose: 'Reception',
      scheduledAt: DateTime(2026, 11, 21, 10, 15),
      verifiedAt: DateTime(2026, 11, 21, 10, 17),
    ),
  ];

  List<LogEntry> get logs => List.unmodifiable(_logs);

  LogEntry? addLog({
    required Site site,
    required String category,
    required String text,
  }) {
    if (!_device.isOnline || text.trim().isEmpty) return null;
    final entry = LogEntry(
      reference: 'LOG-${_nextLog++}',
      site: site,
      at: _device.now,
      author: employeeName,
      category: category,
      text: text.trim(),
    );
    _logs.insert(0, entry);
    notifyListeners();
    return entry;
  }

  void setCheck(SiteForm form, int index, {required bool ticked}) {
    ticked ? form.ticked.add(index) : form.ticked.remove(index);
    notifyListeners();
  }

  /// Every check must be ticked before a form can be submitted.
  String? submitForm(SiteForm form) {
    if (!_device.isOnline || form.ticked.length < form.checks.length) {
      return null;
    }
    form
      ..submissionReference = 'SUB-0${_nextSubmission++}'
      ..submittedAt = _device.now;
    notifyListeners();
    return form.submissionReference;
  }

  /// Returns an error message, or null when the visit was verified.
  Future<String?> verifyVisit(SiteVisit visit) async {
    if (!_device.isOnline) {
      return 'You’re offline. Reconnect to verify this visit.';
    }
    final reading = await _device.readLocation();
    if (reading == null) {
      return 'Location access is off. Turn it on and try again.';
    }
    if (reading.point.distanceTo(darlingPark.point) >
        Site.checkInRadiusMetres) {
      return 'You’re more than 150 m from ${darlingPark.name}.';
    }
    visit.verifiedAt = _device.now;
    notifyListeners();
    return null;
  }
}
