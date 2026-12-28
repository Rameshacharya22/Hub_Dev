import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../data/demo_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_validation.dart';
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
  bool _signingIn = false;
  SignInResult? _failure;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_signingIn || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final app = AppScope.read(context);
    setState(() {
      _signingIn = true;
      _failure = null;
    });
    final result = await app.auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() {
      _signingIn = false;
      _failure = result == SignInResult.success ? null : result;
    });
    if (result == SignInResult.success) app.completeSignIn();
  }

  void _clearFailure(String _) {
    if (_failure != null) setState(() => _failure = null);
  }

  void _useDemoAccount() {
    _emailController.text = DemoAuthRepository.email;
    _passwordController.text = DemoAuthRepository.initialPassword;
    setState(() => _failure = null);
  }

  @override
  Widget build(BuildContext context) {
    final offline = _failure == SignInResult.offline;
    final (title, subtitle) = _signingIn
        ? ('Signing in to HUB', 'Please wait while we sign you in.')
        : offline
        ? (
            'You’re offline',
            'Connect to Wi-Fi or mobile data, then try signing in again.',
          )
        : (
            'Sign in to HUB',
            'View your shifts, record attendance and stay in touch with your '
                'team.',
          );

    return AuthPageShell(
      header: 'HUB',
      title: title,
      subtitle: subtitle,
      children: [
        HubCard(
          title: 'Employee sign in',
          children: [
            AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    TextFormField(
                      key: const Key('work-email-field'),
                      controller: _emailController,
                      enabled: !_signingIn,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Work email',
                      ),
                      onChanged: _clearFailure,
                      validator: validateWorkEmail,
                    ),
                    PasswordField(
                      key: const Key('password-field'),
                      label: 'Password',
                      controller: _passwordController,
                      enabled: !_signingIn,
                      onChanged: _clearFailure,
                      onSubmitted: _submit,
                      validator: (value) =>
                          (value ?? '').isEmpty ? 'Enter your password.' : null,
                    ),
                    if (_failure == SignInResult.invalidCredentials)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Incorrect email or password. Try again or reset '
                          'your password.',
                          style: context.text.bodySmall!.copyWith(
                            color: context.hub.error,
                          ),
                        ),
                      ),
                    PrimaryButton(
                      _signingIn
                          ? 'Signing in…'
                          : offline
                          ? 'Try again'
                          : 'Sign in',
                      onPressed: _signingIn ? null : _submit,
                    ),
                    if (!_signingIn)
                      SecondaryButton(
                        'Forgot password?',
                        onPressed: () =>
                            push(context, const PasswordRecoveryScreen()),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (!_signingIn) ...[
          HubCard(
            title: 'Need access?',
            children: [
              Text(
                'Use the email linked to your employee profile. If you haven’t '
                'received an invitation, contact your site supervisor.',
                style: context.text.bodySmall,
              ),
            ],
          ),
          HubCard(
            title: 'Demo version',
            children: [
              Text(
                'This app uses sample data on this device. It is not connected '
                'to a server.',
                style: context.text.bodySmall,
              ),
              SecondaryButton(
                'Fill in the demo account',
                onPressed: _useDemoAccount,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
