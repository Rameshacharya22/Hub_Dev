import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import '../../sites/domain/site.dart';
import '../domain/records_controller.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final logs = AppScope.of(context).records.logs
        .where(
          (log) => '${log.reference} ${log.text} ${log.site.name} ${log.author}'
              .toLowerCase()
              .contains(query),
        )
        .toList();
    return HubPage(
      header: 'Logs',
      children: [
        TextField(
          decoration: const InputDecoration(labelText: 'Search logs'),
          onChanged: (value) => setState(() => _query = value),
        ),
        PrimaryButton(
          'New log entry',
          onPressed: () => push(context, const NewLogScreen()),
        ),
        if (logs.isEmpty)
          const HubCard(
            title: 'No logs found',
            children: [Text('Try a different search.')],
          ),
        for (final log in logs)
          RecordCard(
            meta:
                '${log.reference} · ${log.site.name} · '
                '${formatShortDate(log.at)} ${formatTime(log.at)}',
            title: log.text,
            detail: log.author,
            status: log.category,
          ),
        Text(
          'Use a log for site observations, not to replace incident reporting.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

class NewLogScreen extends StatefulWidget {
  const NewLogScreen({super.key});

  @override
  State<NewLogScreen> createState() => _NewLogScreenState();
}

class _NewLogScreenState extends State<NewLogScreen> {
  Site _site = darlingPark;
  String _category = RecordsController.logCategories.first;
  String _text = '';
  String? _error;

  void _submit() {
    final app = AppScope.read(context);
    final entry = app.records.addLog(
      site: _site,
      category: _category,
      text: _text,
    );
    if (entry == null) {
      setState(
        () => _error = _text.trim().isEmpty
            ? 'Enter your observations.'
            : 'You’re offline. Reconnect to submit this entry.',
      );
      return;
    }
    Navigator.of(context).pop();
    showToast(
      context,
      'Log entry submitted',
      '${entry.reference} · ${entry.site.name}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = AppScope.of(context).device.now;
    return HubPage(
      header: 'New log',
      title: 'New site log',
      subtitle: '$employeeName · Required fields *',
      children: [
        HubCard(
          title: 'Entry details',
          children: [
            HubSelect<Site>(
              label: 'Site *',
              value: _site,
              options: assignedSites,
              labelOf: (site) => site.label,
              onChanged: (value) => setState(() => _site = value),
            ),
            HubSelect<String>(
              label: 'Category *',
              value: _category,
              options: RecordsController.logCategories,
              onChanged: (value) => setState(() => _category = value),
            ),
            InfoItem(
              'Date and time',
              '${formatDate(now)} · ${formatTime(now)} AEDT',
            ),
            HubTextField(
              key: const Key('log-text'),
              label: 'Observations *',
              maxLines: 4,
              error: _error,
              onChanged: (value) => setState(() {
                _text = value;
                _error = null;
              }),
            ),
          ],
        ),
        PrimaryButton('Submit log entry', onPressed: _submit),
      ],
    );
  }
}
