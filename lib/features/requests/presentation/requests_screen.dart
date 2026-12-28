import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/requests_controller.dart';

ChipTone requestTone(RequestStatus status) => switch (status) {
  RequestStatus.pending => ChipTone.pending,
  RequestStatus.approved => ChipTone.success,
  RequestStatus.declined => ChipTone.danger,
  RequestStatus.withdrawn => ChipTone.neutral,
};

class RequestCard extends StatelessWidget {
  const RequestCard(this.request, {super.key});

  final WorkRequest request;

  @override
  Widget build(BuildContext context) => RecordCard(
    meta: '${request.reference} · ${formatShortDate(request.submittedAt)}',
    title: request.type == RequestType.leave
        ? '${request.title} · ${request.days} '
              '${request.days == 1 ? 'day' : 'days'}'
        : request.title,
    detail: request.period,
    status: request.status.label,
    tone: requestTone(request.status),
    onTap: () => push(context, RequestDetailsScreen(request.reference)),
  );
}

/// Receipt used by every request form.
void showRequestReceipt(BuildContext context, WorkRequest request) {
  replaceWith(
    context,
    ReceiptPage(
      title: 'Request submitted',
      subtitle: 'Awaiting supervisor review',
      cardTitle: 'Reference ${request.reference}',
      cardBody:
          '${request.title} · ${request.period}\nYour request stays pending '
          'until $supervisorName approves or declines it.',
      status: 'Pending',
      tone: ChipTone.pending,
      actions: (context) => [
        PrimaryButton(
          'View request',
          onPressed: () =>
              replaceWith(context, RequestDetailsScreen(request.reference)),
        ),
        SecondaryButton('Done', onPressed: () => Navigator.of(context).pop()),
      ],
    ),
  );
}

void showOfflineToast(BuildContext context) => showToast(
  context,
  'Not submitted',
  'You’re offline. Reconnect and try again.',
);

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  RequestStatus _status = RequestStatus.pending;

  @override
  Widget build(BuildContext context) {
    final requests = AppScope.of(context).requests.requests
        .where((r) => r.status == _status)
        .toList();
    return HubPage(
      header: 'Requests',
      title: 'My requests',
      subtitle: 'Track requests and decisions in one place.',
      children: [
        FilterTabs(
          value: _status,
          options: RequestStatus.values,
          labelOf: (status) => status.label,
          onSelected: (status) => setState(() => _status = status),
        ),
        if (requests.isEmpty)
          HubCard(
            title: 'Nothing here',
            children: [
              Text('You have no ${_status.label.toLowerCase()} requests.'),
            ],
          ),
        for (final request in requests) RequestCard(request),
        PrimaryButton(
          'New request',
          onPressed: () => push(context, const _NewRequestScreen()),
        ),
      ],
    );
  }
}

class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen(this.reference, {super.key});

  final String reference;

  Future<void> _withdraw(BuildContext context) async {
    final confirmed = await confirmAction(
      context,
      title: 'Withdraw this request?',
      message: '$reference will no longer be reviewed.',
      confirmLabel: 'Withdraw request',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    AppScope.read(context).requests.withdraw(reference);
    showToast(context, 'Request withdrawn');
  }

  @override
  Widget build(BuildContext context) {
    final request = AppScope.of(context).requests.byReference(reference);
    return HubPage(
      header: 'Request details',
      title: request.title,
      subtitle: '$reference · Submitted ${formatDate(request.submittedAt)}',
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(
            request.status.label,
            tone: requestTone(request.status),
          ),
        ),
        HubCard(
          title: 'Request summary',
          children: [
            InfoItem('Type', request.type.label),
            InfoItem('Details', request.period),
            if (request.days > 0)
              InfoItem('Duration', '${request.days} working days'),
            InfoItem('Reason', request.reason),
            const InfoItem('Reviewer', supervisorName),
          ],
        ),
        if (request.status == RequestStatus.pending) ...[
          EmergencyButton(
            'Withdraw request',
            onPressed: () => _withdraw(context),
          ),
          Text(
            'You can withdraw while the request is pending.',
            style: context.text.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _NewRequestScreen extends StatefulWidget {
  const _NewRequestScreen();

  @override
  State<_NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<_NewRequestScreen> {
  String _subject = '';
  String _message = '';
  bool _submitted = false;

  void _submit() {
    setState(() => _submitted = true);
    if (_subject.trim().isEmpty || _message.trim().isEmpty) return;
    final app = AppScope.read(context);
    final request = app.requests.submit(
      type: RequestType.general,
      title: _subject.trim(),
      from: app.device.now,
      to: app.device.now,
      reason: _message,
    );
    if (request == null) {
      showOfflineToast(context);
    } else {
      showRequestReceipt(context, request);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: 'New request',
      title: 'New request',
      subtitle: 'Ask your site team for assistance. Required fields *',
      children: [
        HubCard(
          title: 'Request details',
          children: [
            InfoItem('Site', darlingPark.label),
            HubTextField(
              label: 'Subject *',
              error: _submitted && _subject.trim().isEmpty
                  ? 'Enter a subject.'
                  : null,
              onChanged: (value) => setState(() => _subject = value),
            ),
            HubTextField(
              label: 'Message *',
              maxLines: 4,
              error: _submitted && _message.trim().isEmpty
                  ? 'Enter a message.'
                  : null,
              onChanged: (value) => setState(() => _message = value),
            ),
          ],
        ),
        PrimaryButton('Submit request', onPressed: _submit),
        Text(
          'This request does not change your roster or attendance.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
