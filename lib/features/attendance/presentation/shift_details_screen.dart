import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../communication/presentation/supervisor_contact.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/shift.dart';
import 'attendance_history_screen.dart';
import 'check_in_screen.dart';
import 'on_shift_screen.dart';
import 'roster_screen.dart';
import 'shift_offer_screen.dart';

class ShiftDetailsScreen extends StatelessWidget {
  const ShiftDetailsScreen(this.shiftId, {super.key});

  final String shiftId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final attendance = app.attendance;
    final shift = attendance.shiftById(shiftId);
    final isToday = isSameDay(shift.start, app.device.now);
    final record = attendance.today?.shift.id == shift.id
        ? attendance.today
        : null;
    final (status, tone) = shiftStatus(shift, attendance);

    return HubPage(
      header: 'Shift details',
      title: formatLongDay(shift.start),
      subtitle: [
        isToday ? 'Today’s shift' : 'Upcoming shift',
        if (!shift.acknowledged) 'Awaiting your acknowledgement',
      ].join(' · '),
      children: [
        HubCard(
          title: shift.site.name,
          children: [
            StatusChip(
              shift.acknowledged ? status : 'Acknowledgement needed',
              tone: tone,
            ),
            Text(
              formatRange(shift.start, shift.end),
              style: context.text.headlineMedium,
            ),
            InfoItem('Position', '${shift.role} · ${shift.site.code}'),
            InfoItem('Site address', shift.site.address),
            const InfoItem('Supervisor', supervisorName),
            if (shift.swapReference != null)
              InfoItem(
                'Swap request',
                '${shift.swapReference} · Awaiting approval',
              ),
          ],
        ),
        if (record != null && record.isOpen)
          PrimaryButton(
            'View active shift',
            onPressed: () => push(context, const OnShiftScreen()),
          )
        else if (record != null)
          PrimaryButton(
            'View attendance',
            onPressed: () => push(context, const AttendanceHistoryScreen()),
          )
        else if (isToday)
          PrimaryButton(
            'Start shift / Check in',
            onPressed: () => push(context, CheckInScreen(shift)),
          )
        else
          Text(
            'Check-in opens on ${formatLongDay(shift.start)}.',
            style: context.text.bodySmall,
          ),
        HubCard(
          title: 'Before your shift',
          children: [
            Text(shift.site.instructions),
            const InfoItem(
              'Unpaid break',
              '30 minutes · Agree timing with supervisor',
            ),
            InfoItem('Net planned hours', formatDuration(shift.plannedNet)),
          ],
        ),
        if (!shift.acknowledged)
          PrimaryButton(
            'Acknowledge roster',
            onPressed: () {
              attendance.acknowledge(shift.id);
              showToast(
                context,
                'Shift acknowledged',
                '${formatDay(shift.start)} now shows as confirmed.',
              );
            },
          ),
        SecondaryButton(
          'Contact supervisor',
          onPressed: () => showSupervisorContact(context),
        ),
        Text(
          'Acknowledging confirms that you have seen the assignment. It does '
          'not check you in.',
          style: context.text.bodySmall,
        ),
        if (record == null && shift.swapReference == null)
          SecondaryButton(
            'Request a shift swap',
            onPressed: () => push(context, ShiftSwapScreen(shift)),
          ),
      ],
    );
  }
}

/// Shared by the check-in and error screens.
class ShiftSummaryCard extends StatelessWidget {
  const ShiftSummaryCard(
    this.shift, {
    this.title = 'Selected shift',
    super.key,
  });

  final Shift shift;
  final String title;

  @override
  Widget build(BuildContext context) => HubCard(
    title: title,
    children: [
      InfoItem('Site', shift.site.label),
      InfoItem(
        'Rostered hours',
        '${formatDate(shift.start)} · ${formatRange(shift.start, shift.end)}',
      ),
      const InfoItem('Required site radius', '150 metres'),
    ],
  );
}
