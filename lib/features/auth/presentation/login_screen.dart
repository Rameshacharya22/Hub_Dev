import 'package:material_ui/material_ui.dart';

import 'password_recovery_screen.dart';
import 'widgets/auth_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _passwordVisible = false;
  bool _showUnavailableNotice = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _showUnavailableNotice = true);
  }

  void _clearUnavailableNotice(String _) {
    if (_showUnavailableNotice) {
      setState(() => _showUnavailableNotice = false);
    }
  }

  Future<void> _openPasswordRecovery() {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => const PasswordRecoveryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthPageShell(
      children: [
        Text('Your workday, connected.', style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        Text(
          'Sign in to view shifts, record attendance and stay in touch with '
          'your team.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        AuthCard(
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Employee sign in', style: textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('work-email-field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    decoration: const InputDecoration(labelText: 'Work email'),
                    onChanged: _clearUnavailableNotice,
                    validator: validateWorkEmail,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('password-field'),
                    controller: _passwordController,
                    obscureText: !_passwordVisible,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _passwordVisible = !_passwordVisible);
                        },
                        tooltip: _passwordVisible
                            ? 'Hide password'
                            : 'Show password',
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    onChanged: _clearUnavailableNotice,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter your password.';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: _openPasswordRecovery,
                    child: const Text('Forgot password?'),
                  ),
                  if (_showUnavailableNotice) ...[
                    const SizedBox(height: 12),
                    const AuthUnavailableNotice(
                      message:
                          'Sign-in is not connected yet. No credentials '
                          'were sent.',
                    ),
                  ],
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        AuthCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Need access?', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(
                'Use the email linked to your employee profile. Contact your '
                'site supervisor if you have not received an invitation.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Text('Employee example', style: textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                'Alex Morgan · EMP-0108',
                style: textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
