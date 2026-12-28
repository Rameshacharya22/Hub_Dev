import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/hub_theme.dart';

class AuthPageShell extends StatelessWidget {
  const AuthPageShell({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: Column(
          children: [
            Container(
              color: Colors.white,
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: 64,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Text(
                          'HUB',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontSize: 22, letterSpacing: 0.4),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => showAccessHelp(context),
                          tooltip: 'Help',
                          icon: const Icon(Icons.help_outline_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: HubColors.border),
            Expanded(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: children,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthCard extends StatelessWidget {
  const AuthCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: HubColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class AuthUnavailableNotice extends StatelessWidget {
  const AuthUnavailableNotice({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: HubColors.errorSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: HubColors.error.withValues(alpha: 0.3)),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: HubColors.error),
        ),
      ),
    );
  }
}

String? validateWorkEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) {
    return 'Enter your work email.';
  }
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid work email.';
  }
  return null;
}

Future<void> showAccessHelp(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Need help signing in?'),
      content: const Text(
        'Use the work email linked to your employee profile. If you have not '
        'received an invitation, contact your site supervisor.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
