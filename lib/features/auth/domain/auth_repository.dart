enum SignInResult { success, invalidCredentials, offline }

abstract interface class AuthRepository {
  Future<SignInResult> signIn({
    required String email,
    required String password,
  });

  /// Always completes the same way, so it never reveals whether an account
  /// exists. Returns false only when the phone is offline.
  Future<bool> requestPasswordReset(String email);

  Future<void> setNewPassword(String password);
}
