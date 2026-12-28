import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../domain/task.dart';
import 'task_details_screen.dart';

ChipTone taskTone(TaskStatus status) => switch (status) {
  TaskStatus.toDo => ChipTone.neutral,
  TaskStatus.inProgress => ChipTone.active,
  TaskStatus.done => ChipTone.success,
};

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  /// Null shows every task.
  TaskStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final tasks = app.tasks.tasks;
    final visible = tasks
        .where((t) => _filter == null || t.status == _filter)
        .toList();
    final open = app.tasks.openCount;

    return HubPage(
      header: 'Tasks',
      title: 'My tasks',
      subtitle: open == 0
          ? 'Darling Park · You’re all caught up'
          : 'Darling Park · $open due today',
      children: [
        HubPair(
          StatCard('Due today', '$open'),
          StatCard(
            'In progress',
            '${tasks.where((t) => t.status == TaskStatus.inProgress).length}',
          ),
        ),
        FilterTabs<TaskStatus?>(
          value: _filter,
          options: const [null, ...TaskStatus.values],
          labelOf: (status) => status?.label ?? 'All',
          onSelected: (status) => setState(() => _filter = status),
        ),
        if (visible.isEmpty)
          const HubCard(
            title: 'No tasks here',
            children: [
              Text(
                'New assignments will appear here when they become available.',
              ),
            ],
          ),
        for (final task in visible)
          RecordCard(
            meta: task.completedAt == null
                ? '${task.reference} · Due ${formatTime(task.due)}'
                : '${task.reference} · Done ${formatTime(task.completedAt!)}',
            title: task.title,
            detail: '${task.priority.label} · Darling Park',
            status: task.status.label,
            tone: taskTone(task.status),
            onTap: () => push(context, TaskDetailsScreen(task.reference)),
          ),
      ],
    );
  }
}
