import '../../../app_state.dart';
import '../../../core/demo/device_services.dart';
import '../../../core/ui.dart';
import '../domain/check_in_rules.dart';
import '../domain/shift.dart';
import 'check_in_problem_screen.dart';
import 'on_shift_screen.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen(this.shift, {super.key});

  final Shift shift;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  LocationReading? _reading;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Also runs when the demo location changes.
    AppScope.of(context);
    _refresh();
  }

  Future<void> _refresh() async {
    final reading = await AppScope.read(context).device.readLocation();
    if (mounted) setState(() => _reading = reading);
  }

  Future<void> _checkIn() async {
    setState(() => _busy = true);
    final problem = await AppScope.read(context).attendance
        .checkInWithGps(widget.shift);
    if (!mounted) return;
    setState(() => _busy = false);
    if (problem == null) {
      openActiveShift(context);
    } else {
      push(context, CheckInProblemScreen(problem, widget.shift));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final now = app.device.now;
    final shift = widget.shift;
    final reading = _reading;
    final distance = reading?.point.distanceTo(shift.site.point).round();
    final problem = validateGpsCheckIn(
      shift: shift,
      now: now,
      online: app.device.isOnline,
      reading: reading,
    );

    return HubPage(
      header: 'Check in',
      title: 'Ready to start?',
      subtitle: '${formatDate(now)} · ${formatTime(now)} AEDT',
      children: [
        HubCard(
          title: shift.site.name,
          children: [
            switch (problem) {
              null => const StatusChip(
                'Ready to check in',
                tone: ChipTone.active,
              ),
              CheckInProblem.offline => const StatusChip(
                'Offline',
                tone: ChipTone.pending,
              ),
              CheckInProblem.locationOff => const StatusChip(
                'Location required',
                tone: ChipTone.danger,
              ),
              _ => const StatusChip(
                'Outside the check-in area',
                tone: ChipTone.danger,
              ),
            },
            Text(
              formatRange(shift.start, shift.end),
              style: context.text.headlineMedium,
            ),
            InfoItem('Assignment', '${shift.role} · ${shift.site.code}'),
            InfoItem(
              'Your location',
              reading == null
                  ? 'Location access is off'
                  : 'Location permission allowed',
            ),
            if (reading != null) ...[
              InfoItem(
                'GPS reading',
                '${reading.point} · Accuracy ${reading.accuracyMetres} m',
              ),
              InfoItem(
                'Distance from site',
                distance! <= 150
                    ? '$distance m · Within the 150 m check-in radius'
                    : '$distance m · Outside the 150 m check-in radius',
              ),
            ],
          ],
        ),
        HubCard(
          title: 'Verification method',
          children: [
            const StatusChip('GPS selected', tone: ChipTone.active),
            Text(
              'Your location is checked when you check in. The time and site '
              'match are saved with your attendance.',
              style: context.text.bodyMedium!.copyWith(
                color: context.hub.muted,
              ),
            ),
            SecondaryButton(
              'Use site QR instead',
              onPressed: () => replaceWith(context, QrCheckInScreen(shift)),
            ),
          ],
        ),
        PrimaryButton('Check in to shift', onPressed: _busy ? null : _checkIn),
        Text(
          'This records attendance for today’s ${shift.site.name} shift.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

class QrCheckInScreen extends StatefulWidget {
  const QrCheckInScreen(this.shift, {super.key});

  final Shift shift;

  @override
  State<QrCheckInScreen> createState() => _QrCheckInScreenState();
}

class _QrCheckInScreenState extends State<QrCheckInScreen> {
  bool _busy = false;

  Future<void> _scan() async {
    setState(() => _busy = true);
    final app = AppScope.read(context);
    final problem = await app.attendance.checkInWithQr(widget.shift);
    if (!mounted) return;
    setState(() => _busy = false);
    if (problem != null) {
      push(context, CheckInProblemScreen(problem, widget.shift));
      return;
    }
    final time = formatTime(app.attendance.today!.checkedInAt);
    replaceWith(
      context,
      ReceiptPage(
        title: 'QR check-in confirmed',
        subtitle: 'Attendance recorded',
        cardTitle: 'You’re checked in',
        cardBody:
            '${widget.shift.site.name} · $time AEDT\nVerification: site QR',
        status: 'Confirmed',
        actions: (context) => [
          PrimaryButton(
            'View active shift',
            onPressed: () => openActiveShift(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: 'QR check-in',
      title: 'QR check-in',
      subtitle: '${widget.shift.site.name} · Site verification',
      children: [
        const ScannerPanel(),
        HubCard(
          title: 'Scan the site QR code',
          children: [
            Text(
              'Point your camera at the code posted at the entrance.',
              style: context.text.bodyMedium!.copyWith(
                color: context.hub.muted,
              ),
            ),
            Text(
              'Demo: the camera is simulated. Choose the scan result in More > '
              'Demo controls.',
              style: context.text.bodySmall,
            ),
          ],
        ),
        PrimaryButton('Scan site QR', onPressed: _busy ? null : _scan),
        SecondaryButton(
          'Use GPS instead',
          onPressed: () => replaceWith(context, CheckInScreen(widget.shift)),
        ),
      ],
    );
  }
}
