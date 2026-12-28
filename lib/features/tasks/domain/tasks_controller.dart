import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';
import '../../sites/data/demo_sites.dart';
import '../data/demo_tasks.dart';
import 'task.dart';

class TasksController extends ChangeNotifier {
  TasksController(this._device);

  final DeviceServices _device;
  final List<GuardTask> _tasks = demoTasks();

  List<GuardTask> get tasks => List.unmodifiable(_tasks);

  int get openCount => _tasks.where((t) => t.completedAt == null).length;

  /// The unfinished task that is due first.
  GuardTask? get nextTask {
    final open = _tasks.where((t) => t.completedAt == null).toList()
      ..sort((a, b) => a.due.compareTo(b.due));
    return open.firstOrNull;
  }

  GuardTask byReference(String reference) =>
      _tasks.firstWhere((t) => t.reference == reference);

  void setItem(String reference, int index, {required bool done}) {
    final task = byReference(reference);
    if (task.completedAt != null) return;
    task.checklist[index].done = done;
    notifyListeners();
  }

  void addComment(String reference, String text) {
    byReference(reference).comments
        .add(TaskComment(employeeName, _device.now, text.trim()));
    notifyListeners();
  }

  /// Fails while checklist items remain or the phone is offline.
  bool complete(String reference) {
    final task = byReference(reference);
    if (task.remainingItems > 0 || !_device.isOnline) return false;
    task.completedAt = _device.now;
    notifyListeners();
    return true;
  }
}
