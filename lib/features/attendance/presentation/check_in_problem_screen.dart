import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../communication/presentation/supervisor_contact.dart';
import '../domain/check_in_rules.dart';
import '../domain/shift.dart';
import 'check_in_screen.dart';
import 'shift_details_screen.dart';

/// Explains why nothing was recorded and how to recover.
class CheckInProblemScreen extends StatelessWidget {
  const CheckInProblemScreen(this.problem, this.shift, {super.key});

  final CheckInProblem problem;
  final Shift shift;

  @override
  Widget build(BuildContext context) {
    final copy = _copyFor(problem, shift);
    final canUseGps = problem == CheckInProblem.wrongCode;
    final canUseQr = problem == CheckInProblem.outsideRadius;

    return HubPage(
      header: copy.header,
      title: copy.title,
      subtitle: 'Check-in not recorded',
      subtitleIsError: true,
      children: [
        HubCard(
          title: copy.cardTitle,
          children: [
            StatusChip(copy.status, tone: ChipTone.danger),
            Text(copy.body),
          ],
        ),
        ShiftSummaryCard(shift),
        PrimaryButton(
          'Try again',
          onPressed: () => Navigator.of(context).pop(),
        ),
        if (canUseGps)
          SecondaryButton(
            'Use GPS instead',
            onPressed: () {
              Navigator.of(context).pop();
              replaceWith(context, CheckInScreen(shift));
            },
          ),
        if (canUseQr)
          SecondaryButton(
            'Use site QR instead',
            onPressed: () => replaceWith(context, QrCheckInScreen(shift)),
          ),
        SecondaryButton(
          'Contact supervisor',
          onPressed: () => showSupervisorContact(context),
        ),
        Text(
          'You can’t bypass verification. Contact your supervisor if the '
          'problem continues.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

typedef _Copy = ({
  String header,
  String title,
  String cardTitle,
  String status,
  String body,
});

_Copy _copyFor(CheckInProblem problem, Shift shift) => switch (problem) {
  CheckInProblem.offline => (
    header: 'Offline attendance',
    title: 'You’re offline',
    cardTitle: 'Connection unavailable',
    status: 'Offline',
    body:
        'Connect to the internet to validate your location and submit '
        'attendance.',
  ),
  CheckInProblem.locationOff => (
    header: 'Location error',
    title: 'Location unavailable',
    cardTitle: 'Location access is off',
    status: 'Location required',
    body:
        'HUB can’t find your position because location access is turned off. '
        'Turn it on in your device settings, return to HUB and try again.',
  ),
  CheckInProblem.outsideRadius => (
    header: 'Location error',
    title: 'You’re too far from the site',
    cardTitle: 'Outside the check-in area',
    status: 'More than 150 m away',
    body:
        'Move to within 150 metres of ${shift.site.name}, or scan the QR code '
        'at the site entrance.',
  ),
  CheckInProblem.wrongCode => (
    header: 'Invalid QR code',
    title: 'Invalid QR code',
    cardTitle: 'This code doesn’t match your shift',
    status: 'Code not accepted',
    body:
        'Use the QR code at ${shift.site.name} or switch to GPS verification.',
  ),
  CheckInProblem.notToday => (
    header: 'Check in',
    title: 'This shift isn’t today',
    cardTitle: 'Check-in is closed',
    status: 'Not available',
    body: 'Check-in opens on ${formatLongDay(shift.start)}.',
  ),
  CheckInProblem.alreadyRecorded => (
    header: 'Check in',
    title: 'Attendance already recorded',
    cardTitle: 'You already checked in today',
    status: 'Not available',
    body: 'Open Attendance to see your record for this shift.',
  ),
};

/// Reads the offline flag for screens that must block attendance changes.
bool isOffline(BuildContext context) => !AppScope.read(context).device.isOnline;
