import '../../../core/demo/device_services.dart';
import '../domain/auth_repository.dart';

/// Local sample account for the front-end demo. Nothing is sent anywhere.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._device);

  static const email = 'alex.morgan@hub.example';
  static const initialPassword = 'HubDemo2026';
  static const _delay = Duration(milliseconds: 700);

  final DeviceServices _device;
  String _password = initialPassword;

  @override
  Future<SignInResult> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_delay);
    if (!_device.isOnline) return SignInResult.offline;
    final matches =
        email.trim().toLowerCase() == DemoAuthRepository.email &&
        password == _password;
    return matches ? SignInResult.success : SignInResult.invalidCredentials;
  }

  @override
  Future<bool> requestPasswordReset(String email) async {
    await Future<void>.delayed(_delay);
    return _device.isOnline;
  }

  @override
  Future<void> setNewPassword(String password) async => _password = password;

  bool isCurrentPassword(String password) => password == _password;
}
