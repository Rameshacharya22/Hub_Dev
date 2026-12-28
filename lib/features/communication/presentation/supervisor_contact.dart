import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import 'messages_screen.dart';

Future<void> showSupervisorContact(BuildContext context) async {
  final openMessages = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Duty supervisor', style: context.text.headlineSmall),
      content: Text(
        '$supervisorName\n${darlingPark.name}\n${darlingPark.email}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Close'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Open messages'),
        ),
      ],
    ),
  );
  if ((openMessages ?? false) && context.mounted) {
    push(context, const ConversationScreen('darling-park'));
  }
}
