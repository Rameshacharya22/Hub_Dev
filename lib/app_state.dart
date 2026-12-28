import 'package:flutter/widgets.dart';

import 'core/demo/demo_environment.dart';
import 'features/account/domain/account_controller.dart';
import 'features/attendance/domain/attendance_controller.dart';
import 'features/auth/data/demo_auth_repository.dart';
import 'features/communication/domain/messages_controller.dart';
import 'features/patrol/domain/patrol_controller.dart';
import 'features/records/domain/records_controller.dart';
import 'features/reports/domain/reports_controller.dart';
import 'features/requests/domain/requests_controller.dart';
import 'features/sos/domain/sos_controller.dart';
import 'features/tasks/domain/tasks_controller.dart';

/// Owns the feature controllers and tells the UI when any of them changes.
class AppState extends ChangeNotifier {
  AppState() {
    _create();
  }

  late DemoEnvironment device;
  late DemoAuthRepository auth;
  late AttendanceController attendance;
  late ReportsController reports;
  late TasksController tasks;
  late PatrolController patrol;
  late SosController sos;
  late MessagesController messages;
  late RequestsController requests;
  late RecordsController records;
  late AccountController account;

  bool _signedIn = false;
  bool get signedIn => _signedIn;

  List<ChangeNotifier> get _controllers => [
    device,
    attendance,
    reports,
    tasks,
    patrol,
    sos,
    messages,
    requests,
    records,
    account,
  ];

  void _create() {
    device = DemoEnvironment();
    auth = DemoAuthRepository(device);
    attendance = AttendanceController(device);
    reports = ReportsController(device);
    tasks = TasksController(device);
    patrol = PatrolController(device);
    sos = SosController(device, reports);
    messages = MessagesController(device);
    requests = RequestsController(device);
    records = RecordsController(device);
    account = AccountController(device);
    for (final controller in _controllers) {
      controller.addListener(notifyListeners);
    }
  }

  void completeSignIn() {
    _signedIn = true;
    notifyListeners();
  }

  /// Ends the account session. It does not check the guard out of a shift.
  void signOut() {
    _signedIn = false;
    notifyListeners();
  }

  /// Puts all sample data back to its starting point.
  void resetDemo() {
    final darkMode = account.darkMode;
    final old = _controllers;
    _create();
    account.darkMode = darkMode;
    for (final controller in old) {
      controller.dispose();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({required AppState state, required super.child, super.key})
    : super(notifier: state);

  /// Rebuilds the caller when any state changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// For callbacks and initState, without subscribing.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
