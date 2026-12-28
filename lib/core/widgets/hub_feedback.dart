import 'package:material_ui/material_ui.dart';

import '../theme/hub_theme.dart';
import 'hub_controls.dart';

/// Asks before an action that is hard to undo.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      void close(bool result) => Navigator.of(context).pop(result);
      return Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(title, style: context.text.headlineSmall),
                Text(
                  message,
                  style: context.text.bodyMedium!.copyWith(
                    color: context.hub.muted,
                  ),
                ),
                if (destructive)
                  EmergencyButton(confirmLabel, onPressed: () => close(true))
                else
                  PrimaryButton(confirmLabel, onPressed: () => close(true)),
                SecondaryButton('Cancel', onPressed: () => close(false)),
              ],
            ),
          ),
        ),
      );
    },
  );
  return confirmed ?? false;
}

/// Short confirmation that an action finished.
void showToast(BuildContext context, String title, [String? detail]) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleSmall),
            if (detail != null) Text(detail, style: context.text.bodySmall),
          ],
        ),
        action: SnackBarAction(
          label: 'Dismiss',
          onPressed: messenger.hideCurrentSnackBar,
        ),
      ),
    );
}

void push(BuildContext context, Widget page) {
  Navigator.of(context)
      .push<void>(MaterialPageRoute<void>(builder: (_) => page));
}

void replaceWith(BuildContext context, Widget page) {
  Navigator.of(
    context,
  ).pushReplacement<void, void>(MaterialPageRoute<void>(builder: (_) => page));
}
