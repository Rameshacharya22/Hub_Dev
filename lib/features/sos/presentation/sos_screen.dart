import 'dart:async';

import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../reports/presentation/report_details_screen.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/sos_controller.dart';

/// Opens above the tabs, then shows the linked incident if asked to.
Future<void> openSos(BuildContext context) async {
  final reference = await Navigator.of(
    context,
    rootNavigator: true,
  ).push<String>(MaterialPageRoute(builder: (_) => const SosScreen()));
  if (reference != null && context.mounted) {
    push(context, ReportDetailsScreen(reference));
  }
}

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  late final Timer _ticker;

  /// A finished alert stays visible only on the page that raised it.
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  static String _clock(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:'
      '${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final sos = AppScope.of(context).sos;
    final stage = sos.stage == SosStage.resolved && !_showResult
        ? SosStage.idle
        : sos.stage;
    void close([String? reference]) => Navigator.of(context).pop(reference);

    return switch (stage) {
      SosStage.idle => _SosPage(
        title: 'SOS confirm',
        subtitle: 'Emergency alert',
        isError: true,
        cardTitle: 'Send an SOS?',
        lines: const [
          'Your site and current location will be shared with the duty '
              'supervisor.',
        ],
        actions: [
          EmergencyButton(
            'Confirm SOS',
            onPressed: () {
              setState(() => _showResult = true);
              sos.raise();
            },
          ),
          SecondaryButton('Cancel', onPressed: close),
        ],
      ),
      SosStage.active => _SosPage(
        title: 'Emergency active',
        subtitle: 'Demo alert · Waiting for acknowledgement',
        isError: true,
        cardTitle: '${_clock(sos.elapsed)} elapsed',
        lines: [
          darlingPark.label,
          'Location: ${darlingPark.address}',
          'Supervisor: $supervisorName',
        ],
        actions: [
          PrimaryButton(
            'Simulate supervisor response',
            onPressed: () {
              setState(() => _showResult = true);
              sos.simulateAcknowledgement();
            },
          ),
          SecondaryButton('Back to HUB', onPressed: close),
        ],
      ),
      SosStage.acknowledged => _SosPage(
        title: 'Supervisor acknowledged',
        subtitle: '$supervisorName · ${formatTime(sos.changedAt!)} AEDT',
        cardTitle: 'Help is being coordinated',
        lines: const [
          'Your supervisor received the alert and can see your last reported '
              'location.',
        ],
        status: 'Acknowledged',
        actions: [
          PrimaryButton(
            'Simulate resolution',
            onPressed: () {
              setState(() => _showResult = true);
              sos.simulateResolution();
            },
          ),
          SecondaryButton('Back to HUB', onPressed: close),
        ],
      ),
      SosStage.resolved => _SosPage(
        title: 'Emergency resolved',
        subtitle: 'Closed by supervisor · ${formatTime(sos.changedAt!)} AEDT',
        cardTitle: 'Linked incident · ${sos.incidentReference}',
        lines: const [
          'The emergency alert is closed. Review the linked incident or return '
              'to HUB.',
        ],
        status: 'Resolved',
        actions: [
          PrimaryButton(
            'View linked incident',
            onPressed: () => close(sos.incidentReference),
          ),
          SecondaryButton('Back to HUB', onPressed: close),
        ],
      ),
    };
  }
}

class _SosPage extends StatelessWidget {
  const _SosPage({
    required this.title,
    required this.subtitle,
    required this.cardTitle,
    required this.lines,
    required this.actions,
    this.isError = false,
    this.status,
  });

  final String title;
  final String subtitle;
  final bool isError;
  final String cardTitle;
  final List<String> lines;
  final String? status;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: title,
      title: title,
      subtitle: subtitle,
      subtitleIsError: isError,
      action: HeaderAction.none,
      children: [
        HubCard(
          title: cardTitle,
          children: [
            for (final line in lines)
              Text(
                line,
                style: context.text.bodyMedium!.copyWith(
                  color: context.hub.muted,
                ),
              ),
            if (status != null) StatusChip(status!, tone: ChipTone.success),
          ],
        ),
        ...actions,
        Text(
          'Demo only: no alert is sent to anyone. In a real emergency call '
          '000.',
          style: context.text.bodySmall!.copyWith(color: context.hub.error),
        ),
      ],
    );
  }
}
