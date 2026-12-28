import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../domain/account_controller.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  Future<void> _delete(BuildContext context, ProfileDocument document) async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete this document?',
      message: '${document.fileName} will be removed from your profile.',
      confirmLabel: 'Delete document',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    AppScope.read(context).account.deleteDocument(document);
    showToast(context, 'Document deleted');
  }

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    return HubPage(
      header: 'Documents',
      title: 'My documents',
      subtitle: 'Private profile files',
      children: [
        if (account.documents.isEmpty)
          const HubCard(
            title: 'No documents',
            children: [Text('Files you add will appear here.')],
          ),
        for (final document in account.documents)
          HubCard(
            children: [
              Text(document.title, style: context.text.titleSmall),
              Text(
                '${document.fileName} · Added ${formatDate(document.addedAt)}',
                style: context.text.bodySmall,
              ),
              SecondaryButton(
                'Delete',
                onPressed: () => _delete(context, document),
              ),
            ],
          ),
        PrimaryButton(
          'Add sample document',
          onPressed: () {
            account.addSampleDocument();
            showToast(context, 'Document added');
          },
        ),
        Text(
          'File upload is simulated in this demo.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
