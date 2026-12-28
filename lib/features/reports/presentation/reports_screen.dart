import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/report.dart';
import 'report_details_screen.dart';
import 'report_form_screen.dart';

ChipTone reportStatusTone(ReportStatus status) => switch (status) {
  ReportStatus.submitted => ChipTone.pending,
  ReportStatus.assigned || ReportStatus.inProgress => ChipTone.active,
  ReportStatus.escalated => ChipTone.danger,
  ReportStatus.resolved => ChipTone.success,
};

ChipTone reportLevelTone(ReportLevel level) => switch (level) {
  ReportLevel.low => ChipTone.neutral,
  ReportLevel.medium => ChipTone.pending,
  ReportLevel.high => ChipTone.danger,
};

String levelText(Report report) =>
    '${report.level.label} '
    '${report.kind == ReportKind.incident ? 'severity' : 'risk'}';

enum _StatusFilter {
  all('All statuses'),
  open('Open'),
  resolved('Resolved');

  const _StatusFilter(this.label);
  final String label;
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen(this.kind, {super.key});

  final ReportKind kind;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _query = '';
  bool _mineOnly = false;
  _StatusFilter _status = _StatusFilter.all;

  bool _matches(Report report) {
    if (_mineOnly && report.reportedBy != employeeName) return false;
    if (_status == _StatusFilter.open && !report.status.isOpen) return false;
    if (_status == _StatusFilter.resolved && report.status.isOpen) return false;
    final query = _query.trim().toLowerCase();
    return '${report.reference} ${report.title} ${report.site.name}'
        .toLowerCase()
        .contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final kind = widget.kind;
    final all = app.reports.ofKind(kind);
    final mine = all.where((r) => r.reportedBy == employeeName);
    final visible = all.where(_matches).toList();

    return HubPage(
      header: '${kind.title}s',
      children: [
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(labelText: 'Search ${kind.noun}s'),
        ),
        HubPair(
          FilterMenu<bool>(
            tooltip: 'Filter by reporter',
            value: _mineOnly,
            options: const [false, true],
            labelOf: (mine) => mine ? 'Reported by me' : 'My sites',
            onSelected: (value) => setState(() => _mineOnly = value),
          ),
          FilterMenu(
            tooltip: 'Filter by status',
            value: _status,
            options: _StatusFilter.values,
            labelOf: (status) => status.label,
            onSelected: (value) => setState(() => _status = value),
          ),
        ),
        HubPair(
          StatCard('My reports', '${mine.length}'),
          StatCard('Still open', '${all.where((r) => r.status.isOpen).length}'),
        ),
        PrimaryButton(
          'Report ${kind.noun}',
          onPressed: () => push(context, ReportFormScreen(kind)),
        ),
        if (visible.isEmpty)
          HubCard(
            title: 'No ${kind.noun}s found',
            children: const [Text('Try a different search or filter.')],
          ),
        for (final report in visible)
          RecordCard(
            meta:
                '${report.reference} · ${formatShortDate(report.observedAt)} '
                '${formatTime(report.observedAt)}',
            title: report.title,
            detail: '${report.site.name} · ${levelText(report)}',
            status: report.status.label,
            tone: reportStatusTone(report.status),
            onTap: () => push(context, ReportDetailsScreen(report.reference)),
          ),
      ],
    );
  }
}
