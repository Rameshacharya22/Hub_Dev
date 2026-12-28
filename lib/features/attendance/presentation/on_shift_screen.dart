import 'dart:async';

import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../patrol/presentation/patrols_screen.dart';
import '../../records/presentation/logs_screen.dart';
import '../../reports/domain/report.dart';
import '../../reports/presentation/report_form_screen.dart';
import '../../sos/presentation/sos_screen.dart';
import '../../tasks/presentation/task_details_screen.dart';
import 'check_out_screen.dart';

/// Leaves the check-in steps behind so Back never returns to them.
void openActiveShift(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil<void>(
    MaterialPageRoute<void>(builder: (_) => const OnShiftScreen()),
    (route) => route.isFirst,
  );
}

class OnShiftScreen extends StatefulWidget {
  const OnShiftScreen({super.key});

  @override
  State<OnShiftScreen> createState() => _OnShiftScreenState();
}

class _OnShiftScreenState extends State<OnShiftScreen> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 15),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final record = app.attendance.today;
    // Another tab may have ended the shift while this page was open.
    if (record == null || !record.isOpen) {
      return HubPage(
        header: 'On shift',
        title: 'No active shift',
        subtitle: 'You’re not checked in at the moment.',
        children: [
          PrimaryButton(
            'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      );
    }
    final shift = record.shift;
    final now = app.device.now;
    final nextTask = app.tasks.nextTask;

    return HubPage(
      header: 'On shift',
      title: 'You’re on shift',
      subtitle: '${formatLongDay(shift.start)} · ${shift.site.name}',
      children: [
        HubCard(
          title: 'Attendance confirmed',
          children: [
            StatusChip(record.method.label, tone: ChipTone.success),
            Text(
              formatDuration(record.grossAt(now)),
              style: context.text.headlineMedium,
            ),
            Text(
              'Elapsed at ${formatTime(now)} · Started '
              '${formatTime(record.checkedInAt)}',
              style: context.text.bodySmall,
            ),
            InfoItem(
              'Today’s shift',
              '${formatRange(shift.start, shift.end)} · ${shift.role}',
            ),
          ],
        ),
        EmergencyButton('SOS', onPressed: () => openSos(context)),
        SecondaryButton(
          'View patrols',
          onPressed: () => push(context, const PatrolsScreen()),
        ),
        HubPair(
          StatCard('Planned finish', formatTime(shift.end)),
          const StatCard('Unpaid break', '30 min'),
        ),
        if (nextTask != null)
          HubCard(
            title: 'Your next action',
            children: [
              Text(nextTask.title, style: context.text.titleSmall),
              Text(
                '${nextTask.reference} · ${nextTask.priority.label} · Due '
                '${formatTime(nextTask.due)}',
                style: context.text.bodySmall,
              ),
              PrimaryButton(
                'Open task',
                onPressed: () =>
                    push(context, TaskDetailsScreen(nextTask.reference)),
              ),
            ],
          ),
        HubPair(
          SecondaryButton(
            'Report incident',
            onPressed: () =>
                push(context, const ReportFormScreen(ReportKind.incident)),
          ),
          SecondaryButton(
            'Add log entry',
            onPressed: () => push(context, const NewLogScreen()),
          ),
        ),
        SecondaryButton(
          'Check out of shift',
          onPressed: () => push(context, const CheckOutScreen()),
        ),
        Text(
          'Check out only when your work and handover are complete.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
