import 'package:material_ui/material_ui.dart';

import 'widgets/auth_ui.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _showUnavailableNotice = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _showUnavailableNotice = true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthPageShell(
      children: [
        Text('Reset your password', style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        Text(
          'Enter the work email linked to your employee profile to request '
          'password reset instructions.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        AuthCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Password recovery', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('recovery-email-field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Work email'),
                  validator: validateWorkEmail,
                  onChanged: (_) {
                    if (_showUnavailableNotice) {
                      setState(() => _showUnavailableNotice = false);
                    }
                  },
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to sign in'),
                ),
                if (_showUnavailableNotice) ...[
                  const SizedBox(height: 12),
                  const AuthUnavailableNotice(
                    message:
                        'Password recovery is not connected yet. No '
                        'request was sent.',
                  ),
                ],
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Send reset instructions'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
