import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/records_controller.dart';

class FormsScreen extends StatelessWidget {
  const FormsScreen({super.key});

  static String _status(SiteForm form) => form.submittedAt != null
      ? 'Complete'
      : form.ticked.isNotEmpty || form.notes.isNotEmpty
      ? 'Draft'
      : 'Not started';

  @override
  Widget build(BuildContext context) {
    final forms = AppScope.of(context).records.forms;
    return HubPage(
      header: 'Forms',
      title: 'Available forms',
      subtitle: 'Required forms are assigned by your site team.',
      children: [
        for (final form in forms)
          RecordCard(
            meta: 'Darling Park · ${form.required ? 'Required' : 'Optional'}',
            title: form.title,
            detail: form.submittedAt == null
                ? form.description
                : '${form.submissionReference} · Submitted '
                      '${formatTime(form.submittedAt!)}',
            status: _status(form),
            tone: form.submittedAt != null
                ? ChipTone.success
                : _status(form) == 'Draft'
                ? ChipTone.pending
                : ChipTone.neutral,
            onTap: form.submittedAt == null
                ? () => push(context, _CompleteFormScreen(form))
                : null,
          ),
      ],
    );
  }
}

class _CompleteFormScreen extends StatelessWidget {
  const _CompleteFormScreen(this.form);

  final SiteForm form;

  void _submit(BuildContext context) {
    final reference = AppScope.read(context).records.submitForm(form);
    if (reference == null) {
      showToast(
        context,
        'Form not submitted',
        'You’re offline. Your draft is kept.',
      );
      return;
    }
    Navigator.of(context).pop();
    showToast(context, 'Form submitted', reference);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final remaining = form.checks.length - form.ticked.length;
    return HubPage(
      header: 'Complete form',
      title: form.title,
      subtitle: '${darlingPark.label} · ${formatDate(app.device.now)}',
      children: [
        HubCard(
          title: 'Required checks',
          children: [
            for (final (index, check) in form.checks.indexed)
              HubCheckRow(
                label: '$check *',
                value: form.ticked.contains(index),
                onChanged: (value) =>
                    app.records.setCheck(form, index, ticked: value),
              ),
          ],
        ),
        HubCard(
          title: 'Notes',
          children: [
            HubTextField(
              label: 'Outstanding actions',
              initialValue: form.notes,
              maxLines: 3,
              onChanged: (value) => form.notes = value,
            ),
          ],
        ),
        PrimaryButton(
          'Submit form',
          onPressed: remaining == 0 ? () => _submit(context) : null,
        ),
        Text(
          remaining == 0
              ? 'All required checks are complete.'
              : '$remaining required ${remaining == 1 ? 'check' : 'checks'} '
                    'left. Your answers are kept if you leave this page.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
