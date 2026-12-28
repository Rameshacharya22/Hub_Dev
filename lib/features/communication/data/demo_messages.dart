import '../../sites/data/demo_sites.dart';
import '../domain/messages_controller.dart';

DateTime _at(int day, int hour, int minute) =>
    DateTime(2026, 11, day, hour, minute);

List<Conversation> demoConversations() => [
  Conversation(
    id: 'operations',
    name: 'Operations team',
    members: 14,
    unread: true,
    messages: [
      ChatMessage(
        supervisorName,
        _at(23, 6, 45),
        'Facilities inspection at 09:30. Please keep the access route '
        'supervised.',
      ),
    ],
  ),
  Conversation(
    id: 'darling-park',
    name: 'Darling Park team',
    members: 10,
    messages: [
      ChatMessage(
        supervisorName,
        _at(22, 18, 45),
        'Please keep the B1 access route supervised until facilities arrive.',
      ),
      ChatMessage(
        employeeName,
        _at(22, 18, 47),
        'Understood. Reception is covering the route while I check the visitor '
        'record.',
      ),
      ChatMessage(
        'Grace Turner',
        _at(22, 18, 55),
        'Reception handover noted. Thanks, Alex.',
      ),
    ],
  ),
  Conversation(
    id: 'port-botany',
    name: 'Port Botany team',
    members: 8,
    messages: [
      ChatMessage(
        'James Wilson',
        _at(23, 5, 40),
        'Bay 3 clean-up underway. Alternate route in use.',
      ),
    ],
  ),
];

Broadcast demoBroadcast() => Broadcast(
  title: 'Morning site update',
  sender: supervisorName,
  sentAt: _at(23, 6, 15),
  intro:
      'From today, please complete the handover checklist before leaving your '
      'assigned position.',
  points: const [
    'Review outstanding access issues with the incoming guard.',
    'Confirm the incoming team has the site notes and understands temporary '
        'access changes.',
    'Record unresolved actions in the site log and notify your supervisor.',
  ],
);

List<HubNotification> demoNotifications() => [
  HubNotification(
    NotificationTarget.task,
    _at(23, 6, 50),
    'Visitor access task due at 12:00',
    'TSK-0316 · Darling Park',
  ),
  HubNotification(
    NotificationTarget.leave,
    _at(23, 6, 45),
    'Your leave request is being reviewed',
    'LV-0094 · 08 - 10 Dec · $supervisorName',
  ),
  HubNotification(
    NotificationTarget.broadcast,
    _at(23, 6, 15),
    'Morning site update',
    '$supervisorName · Acknowledgement requested',
  ),
  HubNotification(
    NotificationTarget.roster,
    _at(22, 16, 20),
    'Your next roster is available',
    '24 Nov shift at Darling Park needs acknowledgement.',
    read: true,
  ),
  HubNotification(
    NotificationTarget.requests,
    _at(21, 15, 20),
    'Profile update request received',
    'REQ-0161 · Awaiting review',
    read: true,
  ),
];
