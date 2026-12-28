String? validateWorkEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your work email.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid work email.';
  }
  return null;
}

String? validateNewPassword(String? value) {
  if ((value ?? '').length < 8) return 'Use at least 8 characters.';
  return null;
}

String? validatePasswordMatch(String password, String confirmation) {
  if (password != confirmation) {
    return 'Passwords don’t match. Re-enter your new password.';
  }
  return null;
}
