import '../../sites/data/demo_sites.dart';
import '../domain/task.dart';

DateTime _today(int hour, int minute) => DateTime(2026, 11, 23, hour, minute);

List<GuardTask> demoTasks() => [
  GuardTask(
    reference: 'TSK-0316',
    title: 'Review visitor access issue',
    description:
        'Review the flagged visitor sign-in, confirm authorization with '
        'reception and record the outcome in the site log.',
    due: _today(12, 0),
    priority: TaskPriority.high,
    checklist: [
      ChecklistItem('Review visitor sign-in record', done: true),
      ChecklistItem('Confirm access authorization'),
      ChecklistItem('Record resolution notes'),
    ],
    comments: [
      TaskComment(
        supervisorName,
        _today(6, 40),
        'Please confirm the visitor’s authorization with reception before '
        'closing this task.',
      ),
    ],
  ),
  GuardTask(
    reference: 'TSK-0322',
    title: 'Confirm reception handover',
    description:
        'Meet the outgoing guard at reception and confirm the handover notes.',
    due: _today(11, 0),
    priority: TaskPriority.medium,
    checklist: [
      ChecklistItem('Read the handover notes'),
      ChecklistItem('Confirm open issues with reception'),
    ],
  ),
  GuardTask(
    reference: 'TSK-0323',
    title: 'Add end-of-shift notes',
    description: 'Record anything the next guard needs to know.',
    due: _today(18, 45),
    priority: TaskPriority.low,
    checklist: [ChecklistItem('Write the notes in the site log')],
  ),
  GuardTask(
    reference: 'TSK-0305',
    title: 'Verify lobby readiness',
    description: 'Check the lobby before the building opens.',
    due: _today(7, 0),
    priority: TaskPriority.medium,
    checklist: [ChecklistItem('Check lobby entrances', done: true)],
    completedAt: _today(6, 50),
  ),
];
