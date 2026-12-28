import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../domain/attendance_controller.dart';
import '../domain/shift.dart';
import 'shift_details_screen.dart';
import 'shift_offer_screen.dart';

/// Status shown for a shift, based on what has actually been recorded.
(String, ChipTone) shiftStatus(Shift shift, AttendanceController attendance) {
  final today = attendance.today;
  if (today != null && today.shift.id == shift.id) {
    return today.isOpen
        ? ('On shift', ChipTone.success)
        : ('Completed', ChipTone.neutral);
  }
  if (shift.swapReference != null) return ('Swap pending', ChipTone.pending);
  if (!shift.acknowledged) return ('Acknowledge', ChipTone.pending);
  return ('Confirmed', ChipTone.success);
}

enum _RosterFilter {
  all('All shifts'),
  needsResponse('Needs response'),
  confirmed('Confirmed');

  const _RosterFilter(this.label);
  final String label;
}

class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key});

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  static final _weeks = [
    DateTime(2026, 11, 23),
    DateTime(2026, 11, 30),
    DateTime(2026, 12, 7),
  ];

  DateTime _week = _weeks.first;
  DateTime? _day;
  _RosterFilter _filter = _RosterFilter.all;

  static String _weekLabel(DateTime monday) {
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    return '${formatShortDate(monday)} - ${formatShortDate(sunday)}';
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final attendance = app.attendance;
    final today = app.device.now;
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(_week.year, _week.month, _week.day + i),
    ];
    final weekShifts = attendance.shifts
        .where((s) => days.any((d) => isSameDay(d, s.start)))
        .toList();
    final visible = weekShifts
        .where((s) => _day == null || isSameDay(s.start, _day!))
        .where(
          (s) => switch (_filter) {
            _RosterFilter.all => true,
            _RosterFilter.needsResponse => !s.acknowledged,
            _RosterFilter.confirmed => s.acknowledged,
          },
        )
        .toList();

    return HubPage(
      header: 'Roster',
      children: [
        HubPair(
          FilterMenu(
            tooltip: 'Choose a week',
            value: _week,
            options: _weeks,
            labelOf: _weekLabel,
            onSelected: (week) => setState(() {
              _week = week;
              _day = null;
            }),
          ),
          FilterMenu(
            tooltip: 'Filter shifts',
            value: _filter,
            options: _RosterFilter.values,
            labelOf: (filter) => filter.label,
            onSelected: (filter) => setState(() => _filter = filter),
          ),
        ),
        _WeekStrip(
          days: days,
          today: today,
          selected: _day,
          onSelected: (day) => setState(() => _day = day == _day ? null : day),
        ),
        if (attendance.offerStatus == OfferStatus.open)
          SecondaryButton(
            'View available shift offer',
            onPressed: () => push(context, const ShiftOfferScreen()),
          ),
        Text(
          _day == null
              ? '${_weekLabel(_week)} · ${weekShifts.length} assigned '
                    '${weekShifts.length == 1 ? 'shift' : 'shifts'}'
              : formatLongDay(_day!),
          style: context.text.titleSmall,
        ),
        if (visible.isEmpty)
          HubCard(
            title: 'No shifts to show',
            children: [
              Text(
                'You have no matching shifts for this selection.',
                style: context.text.bodyMedium,
              ),
            ],
          ),
        for (final shift in visible)
          Builder(
            builder: (context) {
              final (label, tone) = shiftStatus(shift, attendance);
              final isToday = isSameDay(shift.start, today);
              return RecordCard(
                meta: '${formatDay(shift.start)}${isToday ? ' · Today' : ''}',
                title: shift.site.name,
                detail:
                    '${formatRange(shift.start, shift.end)} · ${shift.role}',
                status: label,
                tone: tone,
                onTap: () => push(context, ShiftDetailsScreen(shift.id)),
              );
            },
          ),
        Text(
          'Changes to published shifts appear here. Tap a day to see only that '
          'day.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.days,
    required this.today,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> days;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final hub = context.hub;
    return Material(
      color: hub.surface,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (final day in days)
            Expanded(
              child: Semantics(
                button: true,
                selected: day == selected,
                label: formatLongDay(day),
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => onSelected(day),
                  child: Ink(
                    color: day == selected ? hub.action : null,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      spacing: 8,
                      children: [
                        Text(
                          formatDay(day).substring(0, 1),
                          style: context.text.bodySmall!.copyWith(
                            color: day == selected ? Colors.white : null,
                          ),
                        ),
                        Text(
                          '${day.day}',
                          style: context.text.titleSmall!.copyWith(
                            color: day == selected
                                ? Colors.white
                                : isSameDay(day, today)
                                ? hub.accent
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
