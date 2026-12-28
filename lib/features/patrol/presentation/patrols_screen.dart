import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../shell/presentation/hub_shell.dart';
import '../domain/patrol_controller.dart';

class PatrolsScreen extends StatelessWidget {
  const PatrolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final patrol = AppScope.of(context).patrol;
    return HubPage(
      header: 'Patrols',
      title: 'Patrols',
      subtitle: 'Darling Park · Assigned routes',
      action: HeaderAction.notifications,
      children: [
        HubCard(
          title: PatrolController.routeName,
          children: [
            Text(
              '${PatrolController.checkpoints.length} checkpoints · '
              'Approximately 15 min',
              style: context.text.bodyMedium!.copyWith(
                color: context.hub.muted,
              ),
            ),
            if (patrol.isActive)
              StatusChip(
                'In progress · ${patrol.currentIndex} of '
                '${PatrolController.checkpoints.length}',
                tone: ChipTone.active,
              ),
            if (patrol.isComplete)
              StatusChip(
                'Last patrol ${patrol.reference}',
                tone: ChipTone.success,
              ),
          ],
        ),
        if (patrol.isActive)
          PrimaryButton(
            'Continue patrol',
            onPressed: () => push(context, const _CheckpointScreen()),
          )
        else
          PrimaryButton(
            'View patrol',
            onPressed: () => push(context, const _PatrolStartScreen()),
          ),
        if (patrol.isComplete)
          SecondaryButton(
            'View last patrol record',
            onPressed: () => push(context, const _PatrolCompleteScreen()),
          ),
      ],
    );
  }
}

class _PatrolStartScreen extends StatelessWidget {
  const _PatrolStartScreen();

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: 'Patrol start',
      title: 'Patrol start',
      subtitle: PatrolController.routeName,
      action: HeaderAction.notifications,
      children: [
        HubCard(
          title: 'Route overview',
          children: [
            for (final (index, checkpoint)
                in PatrolController.checkpoints.indexed)
              Text(
                '0${index + 1}  ${checkpoint.name}',
                style: context.text.titleSmall,
              ),
          ],
        ),
        PrimaryButton(
          'Start patrol',
          onPressed: () {
            AppScope.read(context).patrol.start();
            replaceWith(context, const _CheckpointScreen());
          },
        ),
        SecondaryButton(
          'Back to patrols',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Moves through the route on one page, so Back leaves the patrol paused.
class _CheckpointScreen extends StatefulWidget {
  const _CheckpointScreen();

  @override
  State<_CheckpointScreen> createState() => _CheckpointScreenState();
}

class _CheckpointScreenState extends State<_CheckpointScreen> {
  bool _choosingReason = false;
  bool _wrongCode = false;
  bool _busy = false;

  void _next() {
    setState(() {
      _choosingReason = false;
      _wrongCode = false;
    });
    if (AppScope.read(context).patrol.isComplete) {
      replaceWith(context, const _PatrolCompleteScreen());
    }
  }

  Future<void> _scan() async {
    setState(() => _busy = true);
    final accepted = await AppScope.read(context).patrol.scanCurrent();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _wrongCode = !accepted;
    });
    if (accepted) _next();
  }

  void _miss(MissedReason reason) {
    AppScope.read(context).patrol.missCurrent(reason);
    _next();
  }

  @override
  Widget build(BuildContext context) {
    final patrol = AppScope.of(context).patrol;
    // Stays on the last checkpoint while the summary page slides in.
    final index = patrol.isComplete
        ? PatrolController.checkpoints.length - 1
        : patrol.currentIndex;
    final checkpoint = PatrolController.checkpoints[index];
    final position =
        '0${index + 1} of 0${PatrolController.checkpoints.length} · '
        '${checkpoint.name}';

    if (_choosingReason) {
      return HubPage(
        header: 'Missed checkpoint',
        title: 'Missed checkpoint',
        subtitle: position,
        subtitleIsError: true,
        action: HeaderAction.notifications,
        children: [
          HubCard(
            title: 'Reason required',
            children: [
              Text(
                'Record why you couldn’t scan this checkpoint.',
                style: context.text.bodyMedium!.copyWith(
                  color: context.hub.muted,
                ),
              ),
            ],
          ),
          for (final reason in MissedReason.values)
            SecondaryButton(reason.label, onPressed: () => _miss(reason)),
          PrimaryButton(
            'Retry scan',
            onPressed: () => setState(() => _choosingReason = false),
          ),
        ],
      );
    }

    return HubPage(
      header: 'Checkpoint scan',
      title: 'Checkpoint scan',
      subtitle: position,
      action: HeaderAction.notifications,
      children: [
        const ScannerPanel(),
        HubCard(
          title: 'Scan checkpoint QR',
          children: [
            Text(
              checkpoint.hint,
              style: context.text.bodyMedium!.copyWith(
                color: context.hub.muted,
              ),
            ),
            if (_wrongCode)
              Semantics(
                liveRegion: true,
                child: Text(
                  'This code doesn’t match ${checkpoint.name}. Try again or '
                  'choose Can’t scan.',
                  style: context.text.bodySmall!.copyWith(
                    color: context.hub.error,
                  ),
                ),
              ),
          ],
        ),
        PrimaryButton('Scan checkpoint', onPressed: _busy ? null : _scan),
        SecondaryButton(
          'Can’t scan',
          onPressed: () => setState(() => _choosingReason = true),
        ),
      ],
    );
  }
}

class _PatrolCompleteScreen extends StatelessWidget {
  const _PatrolCompleteScreen();

  static String _describe(CheckpointResult result) => result.scannedAt == null
      ? 'Missed · ${result.reason!.label}'
      : 'Scanned · ${formatTime(result.scannedAt!)}';

  @override
  Widget build(BuildContext context) {
    final patrol = AppScope.of(context).patrol;
    final missed = patrol.missedCount;
    return HubPage(
      header: 'Patrol complete',
      title: 'Patrol complete',
      subtitle: 'Darling Park · ${PatrolController.routeName}',
      action: HeaderAction.notifications,
      children: [
        HubCard(
          title: 'Patrol record',
          children: [
            Text(
              'Reference ${patrol.reference}',
              style: context.text.titleSmall,
            ),
            StatusChip(
              missed == 0 ? 'All checkpoints scanned' : '$missed missed',
              tone: missed == 0 ? ChipTone.success : ChipTone.pending,
            ),
            for (final (index, result) in patrol.results.indexed)
              InfoItem(
                PatrolController.checkpoints[index].name,
                _describe(result),
              ),
          ],
        ),
        PrimaryButton('Done', onPressed: () => Navigator.of(context).pop()),
        SecondaryButton(
          'Back to Home',
          onPressed: () => HubShell.openTab(context, HubTab.home),
        ),
      ],
    );
  }
}
