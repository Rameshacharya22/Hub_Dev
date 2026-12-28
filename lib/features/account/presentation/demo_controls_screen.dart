import '../../../app_state.dart';
import '../../../core/demo/demo_environment.dart';
import '../../../core/ui.dart';

/// Presenter tools for reaching every state without real hardware.
class DemoControlsScreen extends StatelessWidget {
  const DemoControlsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final device = app.device;
    final now = device.now;
    final endOfShift = DateTime(2026, 11, 23, 19);

    return HubPage(
      header: 'Demo controls',
      title: 'Demo controls',
      subtitle: 'Simulate the phone’s location, camera, network and clock.',
      children: [
        HubCard(
          title: 'Phone',
          children: [
            HubSelect<DemoLocation>(
              label: 'Location',
              value: device.location,
              options: DemoLocation.values,
              labelOf: (value) => value.label,
              onChanged: (value) => device.location = value,
            ),
            HubSelect<DemoQr>(
              label: 'QR code scanned',
              value: device.qr,
              options: DemoQr.values,
              labelOf: (value) => value.label,
              onChanged: (value) => device.qr = value,
            ),
            HubSelect<bool>(
              label: 'Connection',
              value: device.isOnline,
              options: const [true, false],
              labelOf: (online) => online ? 'Online' : 'Offline',
              onChanged: (value) => device.isOnline = value,
            ),
          ],
        ),
        HubCard(
          title: 'Clock',
          children: [
            InfoItem(
              'Demo time',
              '${formatDate(now)} · ${formatTime(now)} AEDT',
            ),
            SecondaryButton(
              'Move forward 2 hours',
              onPressed: () =>
                  device.moveClockTo(now.add(const Duration(hours: 2))),
            ),
            SecondaryButton(
              'Move to 19:00, end of shift',
              onPressed: now.isBefore(endOfShift)
                  ? () => device.moveClockTo(endOfShift)
                  : null,
            ),
          ],
        ),
        EmergencyButton(
          'Reset sample data',
          onPressed: () async {
            final confirmed = await confirmAction(
              context,
              title: 'Reset sample data?',
              message:
                  'Attendance, reports, tasks and messages return to their '
                  'starting point.',
              confirmLabel: 'Reset sample data',
              destructive: true,
            );
            if (!confirmed || !context.mounted) return;
            Navigator.of(context).popUntil((route) => route.isFirst);
            app.resetDemo();
          },
        ),
      ],
    );
  }
}
