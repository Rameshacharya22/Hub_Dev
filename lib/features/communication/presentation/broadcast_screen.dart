import '../../../app_state.dart';
import '../../../core/ui.dart';

class BroadcastScreen extends StatefulWidget {
  const BroadcastScreen({super.key});

  @override
  State<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends State<BroadcastScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.read(context).messages.markBroadcastRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = AppScope.of(context).messages;
    final broadcast = messages.broadcast;
    return HubPage(
      header: 'Broadcast details',
      title: broadcast.title,
      subtitle:
          'Published ${formatDate(broadcast.sentAt)} · '
          '${formatTime(broadcast.sentAt)}',
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(
            broadcast.acknowledged ? 'Acknowledged' : 'Acknowledgement needed',
            tone: broadcast.acknowledged ? ChipTone.success : ChipTone.pending,
          ),
        ),
        HubCard(
          title: 'All employees',
          children: [
            Text('From ${broadcast.sender}', style: context.text.bodySmall),
            Text(broadcast.intro),
            for (final (index, point) in broadcast.points.indexed)
              Text('${index + 1}. $point'),
            Text(
              'Your rostered hours and break arrangements have not changed.',
              style: context.text.bodySmall,
            ),
          ],
        ),
        if (!broadcast.acknowledged)
          PrimaryButton(
            'Acknowledge update',
            onPressed: () {
              messages.acknowledgeBroadcast();
              showToast(context, 'Update acknowledged');
            },
          ),
        Text(
          'Acknowledging confirms that you have read this update. It does not '
          'change your attendance.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
