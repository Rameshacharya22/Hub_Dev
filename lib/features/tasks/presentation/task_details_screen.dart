import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/task.dart';
import 'tasks_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen(this.reference, {super.key});

  final String reference;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final _comment = TextEditingController();
  String? _commentError;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _addComment() {
    if (_comment.text.trim().isEmpty) {
      setState(() => _commentError = 'Enter a comment first.');
      return;
    }
    AppScope.read(context).tasks.addComment(widget.reference, _comment.text);
    _comment.clear();
    setState(() => _commentError = null);
    showToast(context, 'Comment added');
  }

  void _complete() {
    final done = AppScope.read(context).tasks.complete(widget.reference);
    showToast(
      context,
      done ? 'Task completed' : 'Task not completed',
      done
          ? '${widget.reference} is marked as done.'
          : 'You’re offline. Reconnect and try again.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final task = app.tasks.byReference(widget.reference);
    final isDone = task.status == TaskStatus.done;

    return HubPage(
      header: 'Task details',
      title: task.title,
      subtitle: '${task.reference} · ${darlingPark.label}',
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            StatusChip(task.status.label, tone: taskTone(task.status)),
            StatusChip(
              task.priority.label,
              tone: switch (task.priority) {
                TaskPriority.high => ChipTone.danger,
                TaskPriority.medium => ChipTone.pending,
                TaskPriority.low => ChipTone.neutral,
              },
            ),
          ],
        ),
        HubCard(
          title: 'What needs to be done',
          children: [
            Text(task.description),
            HubPair(
              InfoItem('Due today', '${formatTime(task.due)} AEDT'),
              const InfoItem('Assigned to', employeeName),
            ),
          ],
        ),
        HubCard(
          title:
              'Checklist · ${task.doneItems} of ${task.checklist.length} done',
          children: [
            for (final (index, item) in task.checklist.indexed)
              HubCheckRow(
                label: item.label,
                value: item.done,
                onChanged: isDone
                    ? null
                    : (value) =>
                          app.tasks.setItem(task.reference, index, done: value),
              ),
          ],
        ),
        HubCard(
          title: 'Comments',
          children: [
            if (task.comments.isEmpty)
              Text('No comments yet.', style: context.text.bodySmall),
            for (final comment in task.comments) ...[
              Text(
                '${comment.author} · ${formatTime(comment.at)}',
                style: context.text.bodySmall,
              ),
              Text(comment.text),
            ],
            HubTextField(
              key: const Key('task-comment'),
              label: 'Comment',
              controller: _comment,
              error: _commentError,
            ),
            SecondaryButton('Add comment', onPressed: _addComment),
          ],
        ),
        if (!isDone) ...[
          PrimaryButton(
            'Mark task complete',
            onPressed: task.remainingItems == 0 ? _complete : null,
          ),
          if (task.remainingItems > 0)
            Text(
              'Finish the ${task.remainingItems} remaining '
              '${task.remainingItems == 1 ? 'check' : 'checks'} before '
              'completing this task.',
              style: context.text.bodySmall,
            ),
        ],
      ],
    );
  }
}
