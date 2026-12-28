import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../communication/presentation/supervisor_contact.dart';
import '../../records/presentation/visits_screen.dart';
import '../data/demo_sites.dart';
import '../domain/site.dart';

class SitesScreen extends StatelessWidget {
  const SitesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shifts = AppScope.of(context).attendance.shifts;
    return HubPage(
      header: 'Sites',
      title: 'My assigned sites',
      subtitle: '1 primary site · 2 relief sites',
      children: [
        for (final site in assignedSites)
          RecordCard(
            meta:
                '${site.code} · '
                '${shifts.where((s) => s.site.code == site.code).length} '
                'assigned shifts',
            title: site.name,
            detail: site.address,
            status: site.isPrimary ? 'Primary site' : 'Relief site',
            tone: site.isPrimary ? ChipTone.active : ChipTone.neutral,
            onTap: () => push(context, _SiteDetailsScreen(site)),
          ),
      ],
    );
  }
}

class _SiteDetailsScreen extends StatelessWidget {
  const _SiteDetailsScreen(this.site);

  final Site site;

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: 'Site details',
      title: site.name,
      subtitle:
          '${site.code} · ${site.isPrimary ? 'Primary site' : 'Relief site'}',
      children: [
        HubCard(
          title: 'Site contact',
          children: [
            InfoItem('Address', site.address),
            const InfoItem('Supervisor', supervisorName),
            InfoItem('Email', site.email),
            SecondaryButton(
              'Contact supervisor',
              onPressed: () => showSupervisorContact(context),
            ),
          ],
        ),
        const HubCard(
          title: 'Attendance verification',
          children: [
            InfoItem('Check-in radius', '150 m from the site'),
            Text(
              'Allow location access and connect to the internet before '
              'checking in or out. You can also scan the site QR code.',
            ),
          ],
        ),
        HubCard(
          title: 'Shift instructions',
          children: [Text(site.instructions)],
        ),
        if (site.isPrimary)
          SecondaryButton(
            'View site visits',
            onPressed: () => push(context, const VisitsScreen()),
          ),
      ],
    );
  }
}
