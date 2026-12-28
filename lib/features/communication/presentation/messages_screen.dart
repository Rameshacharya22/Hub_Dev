import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/messages_controller.dart';
import 'broadcast_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final messages = app.messages;
    final broadcast = messages.broadcast;
    final query = _query.trim().toLowerCase();
    final visible = messages.conversations
        .where(
          (c) =>
              '${c.name} ${c.messages.last.text}'.toLowerCase().contains(query),
        )
        .toList();
    final showBroadcast = broadcast.title.toLowerCase().contains(query);
    final unread = messages.unreadMessages;

    return HubPage(
      header: 'Messages',
      title: 'Your conversations',
      subtitle: unread == 0
          ? 'You’re up to date'
          : '$unread unread · Chats and broadcasts',
      children: [
        TextField(
          decoration: const InputDecoration(labelText: 'Search messages'),
          onChanged: (value) => setState(() => _query = value),
        ),
        if (!showBroadcast && visible.isEmpty)
          const HubCard(
            title: 'No messages found',
            children: [Text('Try a different search.')],
          ),
        if (showBroadcast)
          RecordCard(
            meta: 'Broadcast · Today ${formatTime(broadcast.sentAt)}',
            title: broadcast.title,
            detail: '${broadcast.sender} · Update for all employees',
            status: broadcast.read ? 'Read' : 'Unread',
            tone: broadcast.read ? ChipTone.neutral : ChipTone.active,
            onTap: () => push(context, const BroadcastScreen()),
          ),
        for (final conversation in visible)
          RecordCard(
            meta:
                '${conversation.name} · '
                '${formatTime(conversation.messages.last.at)}',
            title: conversation.messages.last.text,
            detail: conversation.messages.last.author,
            status: conversation.unread ? 'Unread' : 'Read',
            tone: conversation.unread ? ChipTone.active : ChipTone.neutral,
            onTap: () => push(context, ConversationScreen(conversation.id)),
          ),
      ],
    );
  }
}

class ConversationScreen extends StatefulWidget {
  const ConversationScreen(this.id, {super.key});

  final String id;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _input = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppScope.read(context).messages.markConversationRead(widget.id);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final app = AppScope.read(context);
    final sent = app.messages.send(widget.id, _input.text);
    setState(
      () => _error = sent
          ? null
          : app.device.isOnline
          ? 'Write a message first.'
          : 'You’re offline. Your message was not sent.',
    );
    if (sent) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final conversation = AppScope.of(context).messages.byId(widget.id);
    return HubPage(
      header: 'Conversation',
      title: conversation.name,
      subtitle: 'Site channel · ${conversation.members} members',
      children: [
        for (final message in conversation.messages) _Bubble(message),
        HubTextField(
          key: const Key('message-field'),
          label: 'Message',
          controller: _input,
          error: _error,
          maxLines: 2,
        ),
        PrimaryButton('Send to ${conversation.name}', onPressed: _send),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final hub = context.hub;
    final mine = message.author == employeeName;
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.only(left: mine ? 32 : 0, right: mine ? 0 : 32),
        child: Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              '${mine ? 'You' : message.author} · '
              '${formatShortDate(message.at)} ${formatTime(message.at)}',
              style: context.text.bodySmall,
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mine ? hub.action : hub.surface,
                border: mine ? null : Border.all(color: hub.divider),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message.text,
                style: context.text.bodyMedium!.copyWith(
                  color: mine ? Colors.white : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
