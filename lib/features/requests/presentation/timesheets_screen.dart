import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../attendance/domain/shift.dart';
import '../domain/requests_controller.dart';
import 'requests_screen.dart';

Duration _sum(
  Iterable<AttendanceRecord> records,
  Duration Function(AttendanceRecord) of,
) => records.fold(Duration.zero, (total, record) => total + of(record));

class TimesheetsScreen extends StatelessWidget {
  const TimesheetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final today = app.attendance.today;
    final lastWeek = app.attendance.history
        .where((r) => r.checkedInAt.isBefore(DateTime(2026, 11, 23)))
        .toList();
    final lastNet = _sum(lastWeek, (r) => r.net);

    return HubPage(
      header: 'Timesheets',
      title: 'My timesheets',
      subtitle: 'Track recorded hours and review status by week.',
      children: [
        StatCard('Latest net hours', formatDuration(lastNet)),
        RecordCard(
          meta: '23 - 29 Nov 2026',
          title: 'Current week',
          detail: today == null
              ? 'No hours recorded yet'
              : today.isOpen
              ? '${formatDuration(today.grossAt(app.device.now))} recorded so '
                    'far · 1 shift in progress'
              : '${formatDuration(today.net)} net · 1 completed shift',
          status: 'Draft',
        ),
        RecordCard(
          meta: '16 - 22 Nov 2026',
          title: '${formatDuration(lastNet)} net',
          detail: '${lastWeek.length} completed shifts · Tap for daily hours',
          status: 'Submitted',
          tone: ChipTone.pending,
          onTap: () => push(context, _TimesheetDetails(lastWeek)),
        ),
        const RecordCard(
          meta: '09 - 15 Nov 2026',
          title: '46 h 00 min net',
          detail: '4 completed shifts · Reviewed by Sarah Chen',
          status: 'Approved',
          tone: ChipTone.success,
        ),
        SecondaryButton(
          'Request additional hours',
          onPressed: () => push(context, const _AdditionalHoursScreen()),
        ),
      ],
    );
  }
}

class _TimesheetDetails extends StatelessWidget {
  const _TimesheetDetails(this.records);

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final gross = _sum(records, (r) => r.grossAt(r.checkedInAt));
    final breaks = _sum(records, (r) => r.unpaidBreak);
    return HubPage(
      header: 'Timesheet details',
      title: '16 - 22 November',
      subtitle: 'Alex Morgan · Darling Park · SYD004',
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: StatusChip('Awaiting review', tone: ChipTone.pending),
        ),
        HubPair(
          StatCard('Gross hours', formatDuration(gross)),
          StatCard('Unpaid breaks', formatDuration(breaks)),
        ),
        HubCard(
          title: 'Daily hours',
          children: [
            for (final record in records.reversed)
              InfoItem(
                '${formatDay(record.checkedInAt)} · '
                    '${formatRange(record.checkedInAt, record.checkedOutAt!)}',
                '${formatDuration(record.net)} net'
                    '${record.needsReview ? ' · Extra time under review' : ''}',
              ),
          ],
        ),
        StatCard('Net total', formatDuration(gross - breaks)),
      ],
    );
  }
}

class _AdditionalHoursScreen extends StatefulWidget {
  const _AdditionalHoursScreen();

  @override
  State<_AdditionalHoursScreen> createState() => _AdditionalHoursScreenState();
}

class _AdditionalHoursScreenState extends State<_AdditionalHoursScreen> {
  DateTime _from = DateTime(2026, 11, 21, 19);
  DateTime _to = DateTime(2026, 11, 21, 19, 30);
  String _reason = '';
  bool _confirmed = false;
  bool _submitted = false;

  DateTime _onDay(DateTime day, DateTime time) =>
      DateTime(day.year, day.month, day.day, time.hour, time.minute);

  void _submit() {
    setState(() => _submitted = true);
    final requests = AppScope.read(context).requests;
    if (requests.validateAdditionalHours(_from, _to) != null ||
        _reason.trim().isEmpty ||
        !_confirmed) {
      return;
    }
    final request = requests.submit(
      type: RequestType.additionalHours,
      title: 'Additional hours · ${formatDuration(_to.difference(_from))}',
      from: _from,
      to: _to,
      reason: _reason,
    );
    if (request == null) {
      showOfflineToast(context);
    } else {
      showRequestReceipt(context, request);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final error = app.requests.validateAdditionalHours(_from, _to);
    final errorStyle = context.text.bodySmall!.copyWith(
      color: context.hub.error,
    );
    return HubPage(
      header: 'Additional hours request',
      title: 'Additional hours',
      subtitle: 'Add a reason for time beyond your rostered shift.',
      children: [
        HubCard(
          title: 'Request details',
          children: [
            HubDateField(
              label: 'Date worked *',
              value: _from,
              first: DateTime(2026, 11),
              last: app.device.now,
              onChanged: (day) => setState(() {
                _from = _onDay(day, _from);
                _to = _onDay(day, _to);
              }),
            ),
            HubPair(
              HubTimeField(
                label: 'From *',
                value: _from,
                onChanged: (value) => setState(() => _from = value),
              ),
              HubTimeField(
                label: 'To *',
                value: _to,
                onChanged: (value) => setState(() => _to = value),
              ),
            ),
            if (error != null)
              Text(error, style: errorStyle)
            else
              InfoItem(
                'Additional duration',
                formatDuration(_to.difference(_from)),
              ),
            HubTextField(
              label: 'Reason *',
              maxLines: 3,
              helper: 'Explain the work completed and why it was needed.',
              error: _submitted && _reason.trim().isEmpty
                  ? 'Enter a reason.'
                  : null,
              onChanged: (value) => setState(() => _reason = value),
            ),
            HubCheckRow(
              label: 'I confirm these hours were worked',
              value: _confirmed,
              onChanged: (value) => setState(() => _confirmed = value),
            ),
            if (_submitted && !_confirmed)
              Text('Confirm the hours before submitting.', style: errorStyle),
          ],
        ),
        PrimaryButton('Submit request', onPressed: _submit),
      ],
    );
  }
}
