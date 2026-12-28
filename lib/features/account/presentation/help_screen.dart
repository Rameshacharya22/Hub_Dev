import '../../../core/ui.dart';
import '../../communication/presentation/supervisor_contact.dart';
import '../../sites/data/demo_sites.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: 'Help and legal',
      action: HeaderAction.none,
      children: [
        const HubCard(
          title: 'How to check in',
          children: [
            Text(
              'Connect to the internet and allow location access. Open today’s '
              'shift, confirm the site, then tap Check in to shift.',
            ),
            Text(
              'If a connection or location check fails, no attendance is '
              'recorded. Try again or contact your supervisor.',
            ),
          ],
        ),
        HubCard(
          title: 'Need help with your site?',
          children: [
            InfoItem(
              'Site supervisor',
              '$supervisorName · ${darlingPark.name}',
            ),
            InfoItem('Email', darlingPark.email),
            SecondaryButton(
              'Contact supervisor',
              onPressed: () => showSupervisorContact(context),
            ),
          ],
        ),
        const HubCard(
          title: 'Privacy',
          children: [
            Text(
              'HUB uses your location only for check-in, check-out, site visits '
              'and SOS. This demo keeps sample data on your device and sends '
              'nothing to a server.',
            ),
          ],
        ),
        HubCard(
          title: 'About HUB Employee',
          children: [
            Text(
              'Version 1.0 · Student project prototype',
              style: context.text.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
