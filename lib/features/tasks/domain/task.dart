enum TaskPriority {
  high('High priority'),
  medium('Medium priority'),
  low('Low priority');

  const TaskPriority(this.label);
  final String label;
}

enum TaskStatus {
  toDo('To do'),
  inProgress('In progress'),
  done('Done');

  const TaskStatus(this.label);
  final String label;
}

class ChecklistItem {
  ChecklistItem(this.label, {this.done = false});

  final String label;
  bool done;
}

class TaskComment {
  const TaskComment(this.author, this.at, this.text);

  final String author;
  final DateTime at;
  final String text;
}

class GuardTask {
  GuardTask({
    required this.reference,
    required this.title,
    required this.description,
    required this.due,
    required this.priority,
    required this.checklist,
    this.completedAt,
    List<TaskComment>? comments,
  }) : comments = comments ?? [];

  final String reference;
  final String title;
  final String description;
  final DateTime due;
  final TaskPriority priority;
  final List<ChecklistItem> checklist;
  final List<TaskComment> comments;
  DateTime? completedAt;

  int get doneItems => checklist.where((item) => item.done).length;
  int get remainingItems => checklist.length - doneItems;

  TaskStatus get status {
    if (completedAt != null) return TaskStatus.done;
    return doneItems > 0 ? TaskStatus.inProgress : TaskStatus.toDo;
  }
}
