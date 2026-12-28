import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../auth/data/demo_auth_repository.dart';
import '../../sites/data/demo_sites.dart';
import '../domain/account_controller.dart';
import 'documents_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _phone = TextEditingController(
    text: AppScope.read(context).account.phone,
  );
  late final _address = TextEditingController(
    text: AppScope.read(context).account.address,
  );
  String? _phoneError;
  String? _addressError;

  @override
  void dispose() {
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _save() {
    setState(() {
      _phoneError = validatePhone(_phone.text);
      _addressError = _address.text.trim().isEmpty
          ? 'Enter your contact address.'
          : null;
    });
    if (_phoneError != null || _addressError != null) return;
    AppScope.read(context).account
        .saveContact(phone: _phone.text, address: _address.text);
    showToast(context, 'Profile updated');
  }

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: 'Profile',
      title: employeeName,
      subtitle: '$employeeNumber · Security guard',
      children: [
        HubCard(
          title: 'Personal details',
          children: [
            const InfoItem('Full name', employeeName),
            const InfoItem('Work email', DemoAuthRepository.email),
            HubTextField(
              label: 'Mobile phone',
              controller: _phone,
              keyboardType: TextInputType.phone,
              error: _phoneError,
            ),
            HubTextField(
              label: 'Contact address',
              controller: _address,
              error: _addressError,
              maxLines: 2,
            ),
            PrimaryButton('Save profile changes', onPressed: _save),
          ],
        ),
        HubCard(
          title: 'Work details',
          children: [
            const HubPair(
              InfoItem('Role', 'Security guard'),
              InfoItem('Employment', 'Full-time'),
            ),
            InfoItem('Primary site', darlingPark.label),
            const InfoItem('Supervisor', supervisorName),
          ],
        ),
        SecondaryButton(
          'View my documents',
          onPressed: () => push(context, const DocumentsScreen()),
        ),
        Text(
          'Site assignments and roles are managed by your Admin team.',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
