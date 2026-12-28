import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../shell/presentation/hub_shell.dart';
import '../../sites/data/demo_sites.dart';
import '../../sites/domain/site.dart';
import '../domain/report.dart';
import 'photo_screen.dart';
import 'report_details_screen.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen(this.kind, {super.key});

  final ReportKind kind;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _scroll = ScrollController();
  late final ReportDraft _draft = AppScope.read(context).reports
      .draftFor(widget.kind);
  bool _submitted = false;
  bool _offline = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = AppScope.read(context);
    final kind = widget.kind;
    setState(() {
      _submitted = true;
      _offline = !app.device.isOnline;
    });
    if (_offline || _draft.validate(app.device.now).isNotEmpty) {
      await _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      return;
    }
    final confirmed = await confirmAction(
      context,
      title: 'Submit ${kind.noun}?',
      message: 'Send the report and evidence to site supervision.',
      confirmLabel: 'Submit ${kind.noun}',
    );
    if (!confirmed || !mounted) return;
    final report = app.reports.submit(kind);
    if (report == null) {
      setState(() => _offline = !app.device.isOnline);
      return;
    }
    replaceWith(
      context,
      ReceiptPage(
        title: '${kind.title} submitted',
        subtitle: 'Saved as sample data on this device',
        cardTitle: 'Reference ${report.reference}',
        cardBody:
            'Your report is now in review. Use this reference when following '
            'up.',
        status: 'Submitted',
        actions: (context) => [
          PrimaryButton(
            'View ${kind.noun}',
            onPressed: () =>
                replaceWith(context, ReportDetailsScreen(report.reference)),
          ),
          SecondaryButton(
            'Back to Home',
            onPressed: () => HubShell.openTab(context, HubTab.home),
          ),
        ],
      ),
    );
  }

  Future<void> _addPhoto() async {
    final name = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => PhotoScreen(widget.kind)));
    if (name != null && mounted) setState(() => _draft.photoName = name);
  }

  @override
  Widget build(BuildContext context) {
    final now = AppScope.of(context).device.now;
    final kind = widget.kind;
    final isIncident = kind == ReportKind.incident;
    final errors = _submitted
        ? _draft.validate(now)
        : const <ReportField, String>{};

    final category = HubSelect<String>(
      label: '${kind.categoryName} *',
      value: _draft.category,
      options: kind.categories,
      error: errors[ReportField.category],
      onChanged: (value) => setState(() => _draft.category = value),
    );
    final level = HubSelect<ReportLevel>(
      label: '${kind.levelName} *',
      value: _draft.level,
      options: ReportLevel.values,
      labelOf: (level) => level.label,
      error: errors[ReportField.level],
      onChanged: (value) => setState(() => _draft.level = value),
    );

    return HubPage(
      header: 'Report ${kind.noun}',
      title: isIncident ? 'Report an incident' : 'Report a hazard',
      subtitle: _offline
          ? 'You’re offline. Your draft is kept. Reconnect to submit it.'
          : errors.isEmpty
          ? 'Draft report · Required fields *'
          : 'Check the highlighted fields before submitting',
      subtitleIsError: _offline || errors.isNotEmpty,
      scrollController: _scroll,
      children: [
        HubCard(
          title: '${kind.title} information',
          children: [
            HubSelect<Site>(
              label: 'Site *',
              value: _draft.site,
              options: assignedSites,
              labelOf: (site) => site.label,
              error: errors[ReportField.site],
              onChanged: (value) => setState(() => _draft.site = value),
            ),
            if (!isIncident)
              HubTextField(
                key: const Key('report-location'),
                label: 'Location *',
                initialValue: _draft.location,
                error: errors[ReportField.location],
                onChanged: (value) => setState(() => _draft.location = value),
              ),
            category,
            HubPair(
              HubDateField(
                label: 'Date *',
                value: _draft.observedAt,
                first: DateTime(2026),
                last: now,
                onChanged: (date) => setState(
                  () => _draft.observedAt = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    _draft.observedAt.hour,
                    _draft.observedAt.minute,
                  ),
                ),
              ),
              HubTimeField(
                label: 'Time *',
                value: _draft.observedAt,
                error: errors[ReportField.time],
                onChanged: (time) => setState(() => _draft.observedAt = time),
              ),
            ),
            level,
          ],
        ),
        HubCard(
          title: isIncident ? 'What happened? *' : 'Describe the risk *',
          children: [
            HubTextField(
              key: const Key('report-description'),
              label: 'Description *',
              initialValue: _draft.description,
              maxLines: 4,
              error: errors[ReportField.description],
              onChanged: (value) => setState(() => _draft.description = value),
            ),
            HubTextField(
              label: isIncident ? 'Immediate response' : 'Immediate action',
              initialValue: _draft.immediateAction,
              maxLines: 3,
              onChanged: (value) => _draft.immediateAction = value,
            ),
          ],
        ),
        HubCard(
          title: 'Evidence',
          children: [
            Text(
              _draft.photoName ?? 'No photo attached',
              style: context.text.titleSmall,
            ),
            Text(
              _draft.photoName == null
                  ? 'Optional · Add photo evidence'
                  : '1 attachment · Sample image',
              style: context.text.bodySmall,
            ),
            if (_draft.photoName == null)
              SecondaryButton('Add photo', onPressed: _addPhoto)
            else
              SecondaryButton(
                'Remove photo',
                onPressed: () => setState(() => _draft.photoName = null),
              ),
          ],
        ),
        PrimaryButton('Submit ${kind.noun}', onPressed: _submit),
        Text(
          isIncident
              ? 'If anyone is in immediate danger, call 000 first.'
              : 'Your supervisor will review the risk and assign any '
                    'corrective action.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
