import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../attendance/presentation/attendance_history_screen.dart';
import '../../attendance/presentation/on_shift_screen.dart';
import '../../attendance/presentation/shift_details_screen.dart';
import '../../communication/presentation/broadcast_screen.dart';
import '../../records/presentation/logs_screen.dart';
import '../../reports/domain/report.dart';
import '../../reports/presentation/report_form_screen.dart';
import '../../shell/presentation/hub_shell.dart';
import '../../sites/data/demo_sites.dart';
import '../../sos/presentation/sos_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String _greeting(int hour) => hour < 12
      ? 'Good morning'
      : hour < 17
      ? 'Good afternoon'
      : 'Good evening';

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final now = app.device.now;
    final next = app.attendance.nextShift;
    final broadcast = app.messages.broadcast;

    return HubPage(
      header: 'HUB',
      title: '${_greeting(now.hour)}, ${employeeName.split(' ').first}',
      subtitle: '${formatLongDay(now)} · $employeeNumber · Sample data',
      action: HeaderAction.notifications,
      children: [
        const _TodayCard(),
        EmergencyButton('SOS', onPressed: () => openSos(context)),
        HubPair(
          StatCard(
            'Tasks due today',
            '${app.tasks.openCount}',
            onTap: () => HubShell.openTab(context, HubTab.tasks),
          ),
          StatCard(
            'Unread messages',
            '${app.messages.unreadMessages}',
            onTap: () => HubShell.openTab(context, HubTab.messages),
          ),
        ),
        RecordCard(
          meta: 'Broadcast · ${formatTime(broadcast.sentAt)}',
          title: broadcast.title,
          detail: broadcast.acknowledged
              ? '${broadcast.sender} · Acknowledged'
              : '${broadcast.sender} · Tap to read the team update',
          status: broadcast.read ? 'Read' : 'Unread',
          tone: broadcast.read ? ChipTone.neutral : ChipTone.active,
          onTap: () => push(context, const BroadcastScreen()),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text('Quick actions', style: context.text.titleLarge),
            HubPair(
              SecondaryButton(
                'Report incident',
                onPressed: () =>
                    push(context, const ReportFormScreen(ReportKind.incident)),
              ),
              SecondaryButton(
                'Report hazard',
                onPressed: () =>
                    push(context, const ReportFormScreen(ReportKind.hazard)),
              ),
            ),
            SecondaryButton(
              'Add log entry',
              onPressed: () => push(context, const NewLogScreen()),
            ),
          ],
        ),
        if (next != null)
          RecordCard(
            meta: 'Next shift · ${formatDay(next.start)}',
            title: next.site.name,
            detail:
                '${formatRange(next.start, next.end)} · '
                '${next.acknowledged ? next.role : 'Acknowledge your roster'}',
            status: next.acknowledged ? 'Confirmed' : 'Pending',
            tone: next.acknowledged ? ChipTone.success : ChipTone.pending,
            onTap: () => push(context, ShiftDetailsScreen(next.id)),
          ),
      ],
    );
  }
}

/// Today's shift before check-in, while on duty, and after check-out.
class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final record = app.attendance.today;
    final shift = record?.shift ?? app.attendance.todaysShift;
    if (shift == null) {
      return const HubCard(
        title: 'No shift today',
        children: [Text('Check your roster for your next shift.')],
      );
    }

    final (status, note, headline, detail, action, page) = switch (record) {
      null => (
        'Today’s shift',
        '${shift.site.code} · Today',
        formatRange(shift.start, shift.end),
        '${shift.site.name} · ${shift.role}',
        'View my shift',
        ShiftDetailsScreen(shift.id) as Widget,
      ),
      _ when record.isOpen => (
        'On shift',
        '${shift.site.code} · Today',
        formatDuration(record.grossAt(app.device.now)),
        'Checked in ${formatTime(record.checkedInAt)} · Rostered '
            '${formatRange(shift.start, shift.end)}',
        'View my shift',
        const OnShiftScreen(),
      ),
      _ => (
        'Shift completed',
        'Net worked time',
        formatDuration(record.net),
        '${formatRange(record.checkedInAt, record.checkedOutAt!)} · Gross '
            '${formatDuration(record.grossAt(app.device.now))} · Break '
            '${formatDuration(record.unpaidBreak)}',
        'View attendance',
        const AttendanceHistoryScreen(),
      ),
    };

    return HubCard(
      title: shift.site.name,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusChip(status, tone: ChipTone.success),
            Text(note, style: context.text.bodySmall),
          ],
        ),
        Text(headline, style: context.text.headlineMedium),
        Text(detail, style: context.text.bodySmall),
        PrimaryButton(action, onPressed: () => push(context, page)),
      ],
    );
  }
}
