import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../auth/domain/auth_validation.dart';
import '../../auth/presentation/widgets/auth_ui.dart';
import '../../shell/presentation/more_screen.dart';
import 'help_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;

    Widget toggle(String label, bool value, ValueChanged<bool> onChanged) =>
        Material(
          type: MaterialType.transparency,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label, style: context.text.titleSmall),
            value: value,
            onChanged: onChanged,
          ),
        );

    return HubPage(
      header: 'Settings',
      title: 'App settings',
      subtitle: 'Preferences for your employee workspace.',
      children: [
        HubCard(
          title: 'Appearance and region',
          children: [
            toggle(
              'Dark mode',
              account.darkMode,
              (value) => account.darkMode = value,
            ),
            const InfoItem('Time zone', 'Australia/Sydney'),
          ],
        ),
        HubCard(
          title: 'Notification channels',
          children: [
            toggle(
              'Push notifications',
              account.pushNotifications,
              (value) => account.pushNotifications = value,
            ),
            toggle(
              'Email notifications',
              account.emailNotifications,
              (value) => account.emailNotifications = value,
            ),
          ],
        ),
        const _ChangePasswordCard(),
        SecondaryButton(
          'Help and legal',
          onPressed: () => push(context, const HelpScreen()),
        ),
        SecondaryButton(
          'Sign out',
          onPressed: () => signOutWithConfirmation(context),
        ),
        Text('HUB Employee · Version 1.0', style: context.text.bodySmall),
      ],
    );
  }
}

class _ChangePasswordCard extends StatefulWidget {
  const _ChangePasswordCard();

  @override
  State<_ChangePasswordCard> createState() => _ChangePasswordCardState();
}

class _ChangePasswordCardState extends State<_ChangePasswordCard> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;
    await AppScope.read(context).auth.setNewPassword(_next.text);
    if (!mounted) return;
    _formKey.currentState!.reset();
    _current.clear();
    _next.clear();
    _confirmation.clear();
    FocusScope.of(context).unfocus();
    showToast(context, 'Password updated');
  }

  @override
  Widget build(BuildContext context) {
    return HubCard(
      title: 'Change password',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              PasswordField(
                label: 'Current password',
                controller: _current,
                validator: (value) =>
                    AppScope.read(context).auth.isCurrentPassword(value ?? '')
                    ? null
                    : 'This password is incorrect.',
              ),
              PasswordField(
                label: 'New password',
                controller: _next,
                isNew: true,
                validator: validateNewPassword,
              ),
              PasswordField(
                label: 'Confirm password',
                controller: _confirmation,
                isNew: true,
                validator: (value) =>
                    validatePasswordMatch(_next.text, value ?? ''),
              ),
              PrimaryButton('Update password', onPressed: _update),
            ],
          ),
        ),
      ],
    );
  }
}
