import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../domain/shift.dart';
import 'on_shift_screen.dart';

class AttendanceHistoryScreen extends StatelessWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return HubPage(
      header: 'Attendance history',
      title: 'My attendance',
      subtitle: 'November 2026',
      children: [
        for (final record in app.attendance.history)
          _RecordTile(record, app.device.now),
        Text(
          'Times are AEDT. Totals for the current shift are final after you '
          'check out.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile(this.record, this.now);

  final AttendanceRecord record;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(record.checkedInAt, now);
    final meta = '${formatDay(record.checkedInAt)}${isToday ? ' · Today' : ''}';
    if (record.isOpen) {
      return RecordCard(
        meta: meta,
        title: 'Shift in progress',
        detail: '${formatTime(record.checkedInAt)} - In progress',
        status: 'Checked in',
        tone: ChipTone.success,
        onTap: () => push(context, const OnShiftScreen()),
      );
    }
    return RecordCard(
      meta: meta,
      title: '${formatDuration(record.net)} net',
      detail:
          '${formatRange(record.checkedInAt, record.checkedOutAt!)} · Unpaid '
          'break ${formatDuration(record.unpaidBreak)}',
      status: record.needsReview ? 'Review' : 'Verified',
      tone: record.needsReview ? ChipTone.pending : ChipTone.success,
    );
  }
}
