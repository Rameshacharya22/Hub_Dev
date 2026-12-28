import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';
import '../../sites/data/demo_sites.dart';
import '../data/demo_messages.dart';

class ChatMessage {
  const ChatMessage(this.author, this.at, this.text);

  final String author;
  final DateTime at;
  final String text;
}

class Conversation {
  Conversation({
    required this.id,
    required this.name,
    required this.members,
    required this.messages,
    this.unread = false,
  });

  final String id;
  final String name;
  final int members;
  final List<ChatMessage> messages;
  bool unread;
}

class Broadcast {
  Broadcast({
    required this.title,
    required this.sender,
    required this.sentAt,
    required this.intro,
    required this.points,
  });

  final String title;
  final String sender;
  final DateTime sentAt;
  final String intro;
  final List<String> points;
  bool read = false;
  bool acknowledged = false;
}

enum NotificationTarget { task, leave, broadcast, roster, requests }

class HubNotification {
  HubNotification(
    this.target,
    this.at,
    this.title,
    this.detail, {
    this.read = false,
  });

  final NotificationTarget target;
  final DateTime at;
  final String title;
  final String detail;
  bool read;
}

class MessagesController extends ChangeNotifier {
  MessagesController(this._device);

  final DeviceServices _device;
  final List<Conversation> _conversations = demoConversations();
  final List<HubNotification> _notifications = demoNotifications();
  final Broadcast broadcast = demoBroadcast();

  List<Conversation> get conversations => List.unmodifiable(_conversations);
  List<HubNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadMessages =>
      _conversations.where((c) => c.unread).length + (broadcast.read ? 0 : 1);
  int get unreadNotifications => _notifications.where((n) => !n.read).length;

  Conversation byId(String id) => _conversations.firstWhere((c) => c.id == id);

  void markConversationRead(String id) {
    final conversation = byId(id);
    if (!conversation.unread) return;
    conversation.unread = false;
    notifyListeners();
  }

  void markBroadcastRead() {
    if (broadcast.read) return;
    broadcast.read = true;
    notifyListeners();
  }

  void acknowledgeBroadcast() {
    broadcast
      ..read = true
      ..acknowledged = true;
    for (final notification in _notifications) {
      if (notification.target == NotificationTarget.broadcast) {
        notification.read = true;
      }
    }
    notifyListeners();
  }

  /// Blank messages and messages written offline are not sent.
  bool send(String id, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || !_device.isOnline) return false;
    byId(id).messages.add(ChatMessage(employeeName, _device.now, trimmed));
    notifyListeners();
    return true;
  }

  void markNotificationRead(HubNotification notification) {
    notification.read = true;
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final notification in _notifications) {
      notification.read = true;
    }
    notifyListeners();
  }
}
