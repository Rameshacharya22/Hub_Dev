import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../domain/shift.dart';

void _backToRoster(BuildContext context) =>
    Navigator.of(context).popUntil((route) => route.isFirst);

class ShiftOfferScreen extends StatelessWidget {
  const ShiftOfferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final attendance = app.attendance;
    final offer = attendance.offer;
    final deadline = attendance.offerDeadline;
    final expired = app.device.now.isAfter(deadline);
    final when =
        '${formatDay(offer.start)} · ${formatRange(offer.start, offer.end)}';

    void answer({required bool accept}) {
      attendance.answerOffer(accept: accept);
      replaceWith(
        context,
        accept
            ? ReceiptPage(
                title: 'Shift accepted',
                subtitle: 'Roster updated',
                cardTitle: offer.site.name,
                cardBody: when,
                status: 'Confirmed',
                actions: _receiptActions,
              )
            : const ReceiptPage(
                title: 'Shift declined',
                subtitle: 'Response recorded',
                cardTitle: 'You declined this offer',
                cardBody: 'The shift won’t be added to your roster.',
                actions: _receiptActions,
              ),
      );
    }

    return HubPage(
      header: 'Shift offer',
      title: 'Shift offer',
      subtitle: expired
          ? 'This offer has closed'
          : 'Respond by ${formatLongDay(deadline)} · ${formatTime(deadline)}',
      subtitleIsError: expired,
      action: HeaderAction.notifications,
      children: [
        HubCard(
          title: offer.site.name,
          children: [
            Text(when, style: context.text.titleSmall),
            Text('${offer.role} · 12 hours', style: context.text.bodySmall),
          ],
        ),
        PrimaryButton(
          'Accept shift',
          onPressed: expired ? null : () => answer(accept: true),
        ),
        SecondaryButton(
          'Decline shift',
          onPressed: expired ? null : () => answer(accept: false),
        ),
      ],
    );
  }
}

List<Widget> _receiptActions(BuildContext context) => [
  PrimaryButton('Back to roster', onPressed: () => _backToRoster(context)),
];

class ShiftSwapScreen extends StatefulWidget {
  const ShiftSwapScreen(this.shift, {super.key});

  final Shift shift;

  @override
  State<ShiftSwapScreen> createState() => _ShiftSwapScreenState();
}

class _ShiftSwapScreenState extends State<ShiftSwapScreen> {
  String? _replacement;
  String? _reason;
  bool _submitted = false;

  void _submit() {
    setState(() => _submitted = true);
    if (_replacement == null || _reason == null) return;
    final reference = AppScope.read(context).attendance
        .requestSwap(widget.shift.id);
    replaceWith(
      context,
      ReceiptPage(
        title: 'Swap request sent',
        subtitle: 'Awaiting supervisor approval',
        cardTitle: 'Reference $reference',
        cardBody: 'Keep your original shift until the swap is approved.',
        status: 'Pending',
        tone: ChipTone.pending,
        actions: _receiptActions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shift = widget.shift;
    return HubPage(
      header: 'Shift swap request',
      title: 'Shift swap request',
      subtitle: '${shift.site.name} · ${formatLongDay(shift.start)}',
      action: HeaderAction.notifications,
      children: [
        HubCard(
          title: 'Proposed replacement',
          children: [
            HubSelect<String>(
              label: 'Replacement *',
              value: _replacement,
              options: const ['Jordan Lee', 'Grace Turner', 'James Wilson'],
              error: _submitted && _replacement == null
                  ? 'Choose a replacement.'
                  : null,
              onChanged: (value) => setState(() => _replacement = value),
            ),
            HubSelect<String>(
              label: 'Reason *',
              value: _reason,
              options: const [
                'Schedule conflict',
                'Family commitment',
                'Study or training',
                'Other',
              ],
              error: _submitted && _reason == null ? 'Choose a reason.' : null,
              onChanged: (value) => setState(() => _reason = value),
            ),
          ],
        ),
        PrimaryButton('Submit swap request', onPressed: _submit),
        SecondaryButton('Cancel', onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}
