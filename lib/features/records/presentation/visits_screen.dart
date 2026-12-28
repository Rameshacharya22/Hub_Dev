import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/records_controller.dart';

class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final visits = AppScope.of(context).records.visits;
    return HubPage(
      header: 'Visits',
      title: 'My site visits',
      subtitle: 'Visit checks are separate from shift attendance.',
      children: [
        for (final visit in visits)
          RecordCard(
            meta:
                '${visit.reference} · ${formatShortDate(visit.scheduledAt)} '
                '${formatTime(visit.scheduledAt)}',
            title: 'Darling Park · ${visit.purpose}',
            detail: visit.verifiedAt == null
                ? 'Assigned to $employeeName'
                : 'GPS verified at ${formatTime(visit.verifiedAt!)}',
            status: visit.verifiedAt == null ? 'Assigned' : 'Completed',
            tone: visit.verifiedAt == null ? ChipTone.active : ChipTone.success,
            onTap: visit.verifiedAt == null
                ? () => push(context, _VerifyVisitScreen(visit))
                : null,
          ),
        Text(
          'A visit confirms that a site check happened. It does not start or '
          'end a shift.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

class _VerifyVisitScreen extends StatefulWidget {
  const _VerifyVisitScreen(this.visit);

  final SiteVisit visit;

  @override
  State<_VerifyVisitScreen> createState() => _VerifyVisitScreenState();
}

class _VerifyVisitScreenState extends State<_VerifyVisitScreen> {
  String? _error;

  Future<void> _confirm() async {
    final error = await AppScope.read(context).records
        .verifyVisit(widget.visit);
    if (!mounted) return;
    setState(() => _error = error);
    if (error != null) return;
    Navigator.of(context).pop();
    showToast(context, 'Visit verified', widget.visit.reference);
  }

  @override
  Widget build(BuildContext context) {
    final visit = widget.visit;
    return HubPage(
      header: 'Verify visit',
      title: 'Verify site visit',
      subtitle: '${visit.reference} · Darling Park · ${visit.purpose}',
      children: [
        HubCard(
          title: 'Visit assignment',
          children: [
            InfoItem(
              'Scheduled visit',
              '${formatDate(visit.scheduledAt)} · '
                  '${formatTime(visit.scheduledAt)} AEDT',
            ),
            const InfoItem(
              'Assigned employee',
              '$employeeName · $employeeNumber',
            ),
            InfoItem('Site', darlingPark.label),
          ],
        ),
        if (_error != null)
          HubCard(
            title: 'Visit not verified',
            children: [
              Text(_error!, style: TextStyle(color: context.hub.error)),
            ],
          ),
        PrimaryButton('Confirm visit', onPressed: _confirm),
        Text(
          'Your location is checked when you confirm. You must be within 150 m '
          'of the site.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
