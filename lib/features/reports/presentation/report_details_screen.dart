import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import 'photo_screen.dart';
import 'reports_screen.dart';

class ReportDetailsScreen extends StatefulWidget {
  const ReportDetailsScreen(this.reference, {super.key});

  final String reference;

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final _update = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _update.dispose();
    super.dispose();
  }

  void _addUpdate() {
    if (_update.text.trim().isEmpty) {
      setState(() => _error = 'Enter an update first.');
      return;
    }
    AppScope.read(context).reports.addUpdate(widget.reference, _update.text);
    _update.clear();
    setState(() => _error = null);
    showToast(context, 'Update added');
  }

  @override
  Widget build(BuildContext context) {
    final report = AppScope.of(context).reports.byReference(widget.reference);
    final involved =
        report.reportedBy == employeeName || report.assignedTo == employeeName;

    return HubPage(
      header: '${report.kind.title} details',
      title: report.title,
      subtitle:
          '${report.reference} · ${report.site.name} · '
          '${formatDate(report.observedAt)}',
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            StatusChip(levelText(report), tone: reportLevelTone(report.level)),
            StatusChip(
              report.status.label,
              tone: reportStatusTone(report.status),
            ),
          ],
        ),
        HubCard(
          title: 'Report summary',
          children: [
            Text(report.description),
            if (report.location.isNotEmpty)
              InfoItem('Location', report.location),
            HubPair(
              InfoItem(
                'Reported by',
                '${report.reportedBy} · ${formatTime(report.observedAt)}',
              ),
              InfoItem('Assigned to', report.assignedTo),
            ),
            if (report.immediateAction.isNotEmpty)
              InfoItem('Immediate action', report.immediateAction),
          ],
        ),
        HubCard(
          title: 'Evidence',
          children: [
            if (report.photoName == null)
              const Text('No photo attached.')
            else ...[
              ReportPhoto(report.photoName!),
              Text(report.photoName!, style: context.text.bodySmall),
            ],
          ],
        ),
        HubCard(
          title: 'Activity',
          children: [
            for (final update in report.updates)
              InfoItem(
                '${formatShortDate(update.at)} ${formatTime(update.at)} · '
                '${update.author}',
                update.text,
              ),
          ],
        ),
        if (!report.status.isOpen)
          Text('This report is closed.', style: context.text.bodySmall)
        else if (involved)
          HubCard(
            title: 'Add update',
            children: [
              HubTextField(
                key: const Key('report-update'),
                label: 'Update',
                controller: _update,
                maxLines: 2,
                error: _error,
              ),
              SecondaryButton('Add update', onPressed: _addUpdate),
            ],
          )
        else
          Text(
            'View only · You are not assigned to this ${report.kind.noun}.',
            style: context.text.bodySmall,
          ),
      ],
    );
  }
}
