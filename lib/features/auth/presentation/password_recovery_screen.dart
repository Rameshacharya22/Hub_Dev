import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../domain/auth_validation.dart';
import 'widgets/auth_ui.dart';

const _header = 'Reset password';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _sending = false;
  bool _offline = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    final auth = AppScope.read(context).auth;
    setState(() {
      _sending = true;
      _offline = false;
    });
    final sent = await auth.requestPasswordReset(_emailController.text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _offline = !sent;
    });
    if (sent) push(context, const _CheckInboxScreen());
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageShell(
      header: _header,
      title: 'Reset your password',
      subtitle: 'Recover access to your employee account.',
      children: [
        HubCard(
          title: 'Work email',
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  TextFormField(
                    key: const Key('recovery-email-field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      helperText:
                          'Use the work email linked to your employee profile.',
                    ),
                    validator: validateWorkEmail,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  if (_offline)
                    Text(
                      'You’re offline. Connect to the internet and try again.',
                      style: context.text.bodySmall!.copyWith(
                        color: context.hub.error,
                      ),
                    ),
                  PrimaryButton(
                    _sending ? 'Sending…' : 'Send reset link',
                    onPressed: _sending ? null : _submit,
                  ),
                  SecondaryButton(
                    'Back to sign in',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CheckInboxScreen extends StatelessWidget {
  const _CheckInboxScreen();

  @override
  Widget build(BuildContext context) {
    return AuthPageShell(
      header: _header,
      title: 'Check your inbox',
      subtitle: 'Follow the instructions in the reset email.',
      children: [
        HubCard(
          children: [
            const HubIcon('mail'),
            Text('Password reset email', style: context.text.titleLarge),
            const Text(
              'If an account matches the work email you entered, you’ll '
              'receive a reset link.',
            ),
            Text(
              'Check your spam folder if you don’t see the email.',
              style: context.text.bodySmall,
            ),
            SecondaryButton(
              'Request another link',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        HubCard(
          title: 'Demo version',
          children: [
            Text(
              'No email is sent. Open the next step here instead.',
              style: context.text.bodySmall,
            ),
            SecondaryButton(
              'Open the reset link',
              onPressed: () => push(context, const _NewPasswordScreen()),
            ),
          ],
        ),
        SecondaryButton(
          'Back to sign in',
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    );
  }
}

class _NewPasswordScreen extends StatefulWidget {
  const _NewPasswordScreen();

  @override
  State<_NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<_NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await AppScope.read(context).auth.setNewPassword(_password.text);
    if (mounted) replaceWith(context, const _PasswordUpdatedScreen());
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageShell(
      header: _header,
      title: 'Set a new password',
      subtitle: 'Choose a new password for your HUB employee account.',
      children: [
        HubCard(
          title: 'New password',
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  PasswordField(
                    label: 'New password',
                    controller: _password,
                    isNew: true,
                    helper: 'Use a unique password you don’t use elsewhere.',
                    validator: validateNewPassword,
                  ),
                  PasswordField(
                    label: 'Confirm password',
                    controller: _confirmation,
                    isNew: true,
                    onSubmitted: _submit,
                    validator: (value) =>
                        validatePasswordMatch(_password.text, value ?? ''),
                  ),
                  PrimaryButton('Update password', onPressed: _submit),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PasswordUpdatedScreen extends StatelessWidget {
  const _PasswordUpdatedScreen();

  @override
  Widget build(BuildContext context) {
    return AuthPageShell(
      header: _header,
      title: 'Password reset complete',
      subtitle: 'You can now sign in with your new password.',
      children: [
        HubCard(
          title: 'Password updated',
          children: [
            const Text('Use your new password the next time you sign in.'),
            PrimaryButton(
              'Back to sign in',
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ),
      ],
    );
  }
}
