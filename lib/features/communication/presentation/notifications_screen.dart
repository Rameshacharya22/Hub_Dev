import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../requests/presentation/leave_screen.dart';
import '../../requests/presentation/requests_screen.dart';
import '../../shell/presentation/hub_shell.dart';
import '../../tasks/presentation/task_details_screen.dart';
import '../domain/messages_controller.dart';
import 'broadcast_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _open(BuildContext context, HubNotification notification) {
    AppScope.read(context).messages.markNotificationRead(notification);
    switch (notification.target) {
      case NotificationTarget.task:
        push(context, const TaskDetailsScreen('TSK-0316'));
      case NotificationTarget.leave:
        push(context, const LeaveScreen());
      case NotificationTarget.broadcast:
        push(context, const BroadcastScreen());
      case NotificationTarget.roster:
        HubShell.openTab(context, HubTab.roster);
      case NotificationTarget.requests:
        push(context, const RequestsScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final messages = app.messages;
    final now = app.device.now;
    final today = messages.notifications.where((n) => isSameDay(n.at, now));
    final earlier = messages.notifications.where((n) => !isSameDay(n.at, now));

    Widget tile(HubNotification n) => RecordCard(
      meta: '${n.target.name} · ${formatShortDate(n.at)} ${formatTime(n.at)}',
      title: n.title,
      detail: n.detail,
      status: n.read ? 'Read' : 'Unread',
      tone: n.read ? ChipTone.neutral : ChipTone.active,
      onTap: () => _open(context, n),
    );

    return HubPage(
      header: 'Notifications',
      children: [
        StatCard('Unread', '${messages.unreadNotifications}'),
        SecondaryButton(
          'Mark all read',
          onPressed: messages.unreadNotifications == 0
              ? null
              : messages.markAllNotificationsRead,
        ),
        if (today.isNotEmpty) Text('Today', style: context.text.titleLarge),
        ...today.map(tile),
        if (earlier.isNotEmpty) Text('Earlier', style: context.text.titleLarge),
        ...earlier.map(tile),
      ],
    );
  }
}
