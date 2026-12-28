import '../../../../core/ui.dart';

/// Page frame used before sign-in, without the bottom navigation.
class AuthPageShell extends StatelessWidget {
  const AuthPageShell({
    required this.header,
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  final String header;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: header,
      title: title,
      subtitle: subtitle,
      action: HeaderAction.accessHelp,
      children: children,
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.label,
    required this.controller,
    this.validator,
    this.error,
    this.helper,
    this.enabled = true,
    this.isNew = false,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String? error;
  final String? helper;
  final bool enabled;
  final bool isNew;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: !_visible,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.error,
        helperText: widget.helper,
        suffixIcon: IconButton(
          onPressed: () => setState(() => _visible = !_visible),
          tooltip: _visible ? 'Hide password' : 'Show password',
          icon: HubIcon(_visible ? 'eye_closed' : 'eye'),
        ),
      ),
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
    );
  }
}

Future<void> showAccessHelp(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Need help signing in?', style: context.text.headlineSmall),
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
