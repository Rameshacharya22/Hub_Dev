import '../../../app_state.dart';
import '../../../core/demo/device_services.dart';
import '../../../core/ui.dart';
import '../../shell/presentation/hub_shell.dart';
import '../domain/check_in_rules.dart';
import 'check_in_problem_screen.dart';

class CheckOutScreen extends StatefulWidget {
  const CheckOutScreen({super.key});

  @override
  State<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  static const _breakOptions = [0, 15, 30, 45, 60];

  int _breakMinutes = 30;
  LocationReading? _reading;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AppScope.of(context);
    _readLocation();
  }

  Future<void> _readLocation() async {
    final reading = await AppScope.read(context).device.readLocation();
    if (mounted) setState(() => _reading = reading);
  }

  Future<void> _checkOut() async {
    final attendance = AppScope.read(context).attendance;
    final shift = attendance.today!.shift;
    if (isOffline(context)) {
      push(context, CheckInProblemScreen(CheckInProblem.offline, shift));
      return;
    }
    final confirmed = await confirmAction(
      context,
      title: 'Check out of this shift?',
      message:
          'This ends your attendance at ${shift.site.name}. You can’t check '
          'in to this shift again.',
      confirmLabel: 'Confirm check-out',
    );
    if (!confirmed || !mounted) return;
    final done = await attendance.checkOut(Duration(minutes: _breakMinutes));
    if (!mounted) return;
    if (done) {
      HubShell.openTab(context, HubTab.home);
    } else {
      showToast(
        context,
        'Check-out not recorded',
        'You’re still on shift. Check your connection and break time.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final record = app.attendance.today;
    if (record == null || !record.isOpen) {
      return const HubPage(
        header: 'Check out',
        title: 'No active shift',
        subtitle: 'You’re not checked in at the moment.',
        children: [],
      );
    }
    final now = app.device.now;
    final gross = record.grossAt(now);
    final unpaidBreak = Duration(minutes: _breakMinutes);
    final breakError = validateBreak(unpaidBreak, gross);
    final reading = _reading;
    final distance = reading?.point.distanceTo(record.shift.site.point).round();
    final onSite = distance != null && distance <= 150;

    return HubPage(
      header: 'Check out',
      title: 'Finish your shift',
      subtitle: '${formatShortDate(now)} · ${formatTime(now)} AEDT',
      children: [
        HubCard(
          title: record.shift.site.name,
          children: [
            const StatusChip('Ready to check out', tone: ChipTone.active),
            InfoItem('Actual attendance', formatRange(record.checkedInAt, now)),
            HubPair(
              StatCard('Gross time', formatDuration(gross)),
              StatCard('Break', '$_breakMinutes min'),
            ),
            InfoItem(
              'Estimated net time',
              breakError == null ? formatDuration(gross - unpaidBreak) : '-',
            ),
          ],
        ),
        HubCard(
          title: 'Confirm your break',
          children: [
            HubSelect<int>(
              label: 'Unpaid break duration',
              value: _breakMinutes,
              options: _breakOptions,
              labelOf: (m) => m == 0 ? 'No break taken' : '$m minutes',
              error: breakError,
              onChanged: (value) => setState(() => _breakMinutes = value),
            ),
            Text(
              'Check the actual unpaid break taken before confirming your '
              'hours.',
              style: context.text.bodySmall,
            ),
          ],
        ),
        HubCard(
          title: 'Location evidence',
          children: [
            StatusChip(
              onSite ? 'Within site radius' : 'Not at the site',
              tone: onSite ? ChipTone.success : ChipTone.pending,
            ),
            Text(
              distance == null
                  ? 'Location access is off. Your supervisor will be asked to '
                        'review this record.'
                  : onSite
                  ? '$distance m from ${record.shift.site.name} · Accuracy '
                        '${reading!.accuracyMetres} m'
                  : '$distance m from ${record.shift.site.name}. Your '
                        'supervisor will be asked to review this record.',
              style: context.text.bodySmall,
            ),
          ],
        ),
        PrimaryButton(
          'Check out',
          onPressed: breakError == null ? _checkOut : null,
        ),
        SecondaryButton(
          'Back to on shift',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
