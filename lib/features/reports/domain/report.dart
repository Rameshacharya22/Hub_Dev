import '../../sites/domain/site.dart';

enum ReportKind {
  incident(
    noun: 'incident',
    prefix: 'INC',
    levelName: 'Severity',
    categoryName: 'Type',
    categories: [
      'Restricted access',
      'Theft or loss',
      'Property damage',
      'Injury or medical',
      'Aggressive behaviour',
      'Other',
    ],
  ),
  hazard(
    noun: 'hazard',
    prefix: 'HAZ',
    levelName: 'Risk level',
    categoryName: 'Category',
    categories: [
      'Slip / trip',
      'Obstruction',
      'Electrical',
      'Structural damage',
      'Fire safety',
      'Other',
    ],
  );

  const ReportKind({
    required this.noun,
    required this.prefix,
    required this.levelName,
    required this.categoryName,
    required this.categories,
  });

  final String noun;
  final String prefix;
  final String levelName;
  final String categoryName;
  final List<String> categories;

  String get title => '${noun[0].toUpperCase()}${noun.substring(1)}';
}

enum ReportLevel {
  low('Low'),
  medium('Medium'),
  high('High');

  const ReportLevel(this.label);
  final String label;
}

enum ReportStatus {
  submitted('Submitted'),
  assigned('Assigned'),
  inProgress('In progress'),
  escalated('Escalated'),
  resolved('Resolved');

  const ReportStatus(this.label);
  final String label;
  bool get isOpen => this != ReportStatus.resolved;
}

class ReportUpdate {
  const ReportUpdate(this.at, this.author, this.text);

  final DateTime at;
  final String author;
  final String text;
}

class Report {
  Report({
    required this.kind,
    required this.reference,
    required this.title,
    required this.site,
    required this.level,
    required this.status,
    required this.observedAt,
    required this.reportedBy,
    required this.assignedTo,
    required this.description,
    this.location = '',
    this.immediateAction = '',
    this.photoName,
    List<ReportUpdate>? updates,
  }) : updates = updates ?? [];

  final ReportKind kind;
  final String reference;
  final String title;
  final Site site;
  final ReportLevel level;
  final ReportStatus status;
  final DateTime observedAt;
  final String reportedBy;
  final String assignedTo;
  final String description;
  final String location;
  final String immediateAction;
  final String? photoName;
  final List<ReportUpdate> updates;
}

enum ReportField { site, location, category, level, time, description }

/// What the guard has typed so far. Kept until the report is submitted.
class ReportDraft {
  ReportDraft({required this.kind, required this.observedAt, this.site});

  final ReportKind kind;
  Site? site;
  String location = '';
  String? category;
  ReportLevel? level;
  DateTime observedAt;
  String description = '';
  String immediateAction = '';
  String? photoName;

  static const minimumDescription = 10;

  Map<ReportField, String> validate(DateTime now) {
    final text = description.trim();
    return {
      if (site == null) ReportField.site: 'Choose a site.',
      if (kind == ReportKind.hazard && location.trim().isEmpty)
        ReportField.location: 'Enter where the hazard is.',
      if (category == null)
        ReportField.category: kind == ReportKind.incident
            ? 'Choose an incident type.'
            : 'Choose a hazard category.',
      if (level == null)
        ReportField.level: 'Choose a ${kind.levelName.toLowerCase()}.',
      if (observedAt.isAfter(now))
        ReportField.time: 'The time can’t be in the future.',
      if (text.isEmpty)
        ReportField.description: 'Enter a description before submitting.'
      else if (text.length < minimumDescription)
        ReportField.description: 'Add a little more detail.',
    };
  }
}
