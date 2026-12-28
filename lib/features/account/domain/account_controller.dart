import 'package:flutter/foundation.dart';

import '../../../core/demo/device_services.dart';

class ProfileDocument {
  const ProfileDocument(this.title, this.fileName, this.addedAt);

  final String title;
  final String fileName;
  final DateTime addedAt;
}

String? validatePhone(String value) {
  final digits = value.replaceAll(RegExp(r'[\s()-]'), '');
  return RegExp(r'^\+?\d{8,15}$').hasMatch(digits)
      ? null
      : 'Enter a valid phone number.';
}

class AccountController extends ChangeNotifier {
  AccountController(this._device);

  final DeviceServices _device;

  String phone = '+61 400 000 108';
  String address = '10 Example Street, Sydney NSW 2000';

  bool _darkMode = false;
  bool _push = true;
  bool _email = false;

  bool get darkMode => _darkMode;
  bool get pushNotifications => _push;
  bool get emailNotifications => _email;

  set darkMode(bool value) {
    _darkMode = value;
    notifyListeners();
  }

  set pushNotifications(bool value) {
    _push = value;
    notifyListeners();
  }

  set emailNotifications(bool value) {
    _email = value;
    notifyListeners();
  }

  final List<ProfileDocument> _documents = [
    ProfileDocument(
      'Employment acknowledgement',
      'employment-acknowledgement.pdf',
      DateTime(2025, 5, 12),
    ),
    ProfileDocument(
      'Site induction notes',
      'darling-park-induction.pdf',
      DateTime(2025, 5, 12),
    ),
    ProfileDocument(
      'Contact details',
      'contact-details.pdf',
      DateTime(2026, 11, 20),
    ),
  ];

  List<ProfileDocument> get documents => List.unmodifiable(_documents);

  void saveContact({required String phone, required String address}) {
    this.phone = phone.trim();
    this.address = address.trim();
    notifyListeners();
  }

  void addSampleDocument() {
    _documents.add(
      ProfileDocument('Sample document', 'sample-document.pdf', _device.now),
    );
    notifyListeners();
  }

  void deleteDocument(ProfileDocument document) {
    _documents.remove(document);
    notifyListeners();
  }
}
