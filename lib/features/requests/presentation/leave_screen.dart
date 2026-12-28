import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../domain/requests_controller.dart';
import 'requests_screen.dart';

class LeaveScreen extends StatelessWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requests = AppScope.of(context).requests;
    final pending = requests.leave.where(
      (r) => r.status == RequestStatus.pending,
    );
    final history = requests.leave.where(
      (r) => r.status != RequestStatus.pending,
    );
    return HubPage(
      header: 'Leave',
      title: 'My leave',
      subtitle: 'Plan time away and track your requests.',
      children: [
        HubPair(
          const StatCard(
            'Available days',
            '${RequestsController.availableLeaveDays}',
          ),
          StatCard('Pending days', '${requests.pendingLeaveDays}'),
        ),
        Text(
          'Pending leave is not deducted until it is approved.',
          style: context.text.bodySmall,
        ),
        PrimaryButton(
          'Request leave',
          onPressed: () => push(context, const _RequestLeaveScreen()),
        ),
        if (pending.isNotEmpty)
          Text('Upcoming requests', style: context.text.titleLarge),
        for (final request in pending) RequestCard(request),
        Text('History', style: context.text.titleLarge),
        for (final request in history) RequestCard(request),
      ],
    );
  }
}

class _RequestLeaveScreen extends StatefulWidget {
  const _RequestLeaveScreen();

  @override
  State<_RequestLeaveScreen> createState() => _RequestLeaveScreenState();
}

class _RequestLeaveScreenState extends State<_RequestLeaveScreen> {
  static const _types = ['Annual leave', 'Personal leave', 'Unpaid leave'];

  String _type = _types.first;
  DateTime _from = DateTime(2026, 12, 14);
  DateTime _to = DateTime(2026, 12, 15);
  String _reason = '';
  bool _submitted = false;

  void _submit() {
    setState(() => _submitted = true);
    final requests = AppScope.read(context).requests;
    if (requests.validateLeave(_from, _to) != null || _reason.trim().isEmpty) {
      return;
    }
    final request = requests.submit(
      type: RequestType.leave,
      title: _type,
      from: _from,
      to: _to,
      reason: _reason,
      days: workingDays(_from, _to),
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
    final error = app.requests.validateLeave(_from, _to);
    final days = workingDays(_from, _to);
    final first = dateOnly(app.device.now);
    final last = DateTime(2027, 12, 31);
    return HubPage(
      header: 'Request leave',
      title: 'Request leave',
      subtitle: 'Required fields are marked *',
      children: [
        HubCard(
          title: 'Leave details',
          children: [
            HubSelect<String>(
              label: 'Leave type *',
              value: _type,
              options: _types,
              onChanged: (value) => setState(() => _type = value),
            ),
            HubPair(
              HubDateField(
                label: 'From *',
                value: _from,
                first: first,
                last: last,
                onChanged: (value) => setState(() => _from = value),
              ),
              HubDateField(
                label: 'To *',
                value: _to,
                first: first,
                last: last,
                onChanged: (value) => setState(() => _to = value),
              ),
            ),
            if (error != null)
              Text(
                error,
                style: context.text.bodySmall!.copyWith(
                  color: context.hub.error,
                ),
              )
            else
              InfoItem('Requested duration', '$days working days'),
            HubTextField(
              label: 'Reason *',
              maxLines: 3,
              error: _submitted && _reason.trim().isEmpty
                  ? 'Enter a reason.'
                  : null,
              onChanged: (value) => setState(() => _reason = value),
            ),
          ],
        ),
        HubPair(
          const StatCard(
            'Available now',
            '${RequestsController.availableLeaveDays}',
          ),
          StatCard(
            'If approved',
            error == null
                ? '${RequestsController.availableLeaveDays - days}'
                : '-',
          ),
        ),
        PrimaryButton('Submit leave request', onPressed: _submit),
      ],
    );
  }
}
