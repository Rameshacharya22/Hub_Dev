import 'package:flutter_test/flutter_test.dart';
import 'package:hub_dev/app.dart';
import 'package:hub_dev/app_state.dart';
import 'package:hub_dev/core/ui.dart';
import 'package:hub_dev/features/account/presentation/demo_controls_screen.dart';
import 'package:hub_dev/features/account/presentation/documents_screen.dart';
import 'package:hub_dev/features/account/presentation/help_screen.dart';
import 'package:hub_dev/features/account/presentation/profile_screen.dart';
import 'package:hub_dev/features/account/presentation/settings_screen.dart';
import 'package:hub_dev/features/attendance/presentation/attendance_history_screen.dart';
import 'package:hub_dev/features/attendance/presentation/check_in_screen.dart';
import 'package:hub_dev/features/attendance/presentation/check_out_screen.dart';
import 'package:hub_dev/features/attendance/presentation/on_shift_screen.dart';
import 'package:hub_dev/features/attendance/presentation/roster_screen.dart';
import 'package:hub_dev/features/attendance/presentation/shift_details_screen.dart';
import 'package:hub_dev/features/attendance/presentation/shift_offer_screen.dart';
import 'package:hub_dev/features/auth/presentation/login_screen.dart';
import 'package:hub_dev/features/auth/presentation/password_recovery_screen.dart';
import 'package:hub_dev/features/communication/presentation/broadcast_screen.dart';
import 'package:hub_dev/features/communication/presentation/messages_screen.dart';
import 'package:hub_dev/features/communication/presentation/notifications_screen.dart';
import 'package:hub_dev/features/home/presentation/home_screen.dart';
import 'package:hub_dev/features/patrol/presentation/patrols_screen.dart';
import 'package:hub_dev/features/records/presentation/forms_screen.dart';
import 'package:hub_dev/features/records/presentation/logs_screen.dart';
import 'package:hub_dev/features/records/presentation/visits_screen.dart';
import 'package:hub_dev/features/reports/domain/report.dart';
import 'package:hub_dev/features/reports/presentation/report_details_screen.dart';
import 'package:hub_dev/features/reports/presentation/report_form_screen.dart';
import 'package:hub_dev/features/reports/presentation/reports_screen.dart';
import 'package:hub_dev/features/requests/presentation/leave_screen.dart';
import 'package:hub_dev/features/requests/presentation/requests_screen.dart';
import 'package:hub_dev/features/requests/presentation/timesheets_screen.dart';
import 'package:hub_dev/features/shell/presentation/more_screen.dart';
import 'package:hub_dev/features/sites/presentation/sites_screen.dart';
import 'package:hub_dev/features/sos/presentation/sos_screen.dart';
import 'package:hub_dev/features/tasks/presentation/task_details_screen.dart';
import 'package:hub_dev/features/tasks/presentation/tasks_screen.dart';

import 'support/harness.dart';

final _screens = <String, Widget Function(AppState)>{
  'login': (_) => const LoginScreen(),
  'password recovery': (_) => const PasswordRecoveryScreen(),
  'home': (_) => const HomeScreen(),
  'roster': (_) => const RosterScreen(),
  'shift details': (app) => ShiftDetailsScreen(app.attendance.nextShift!.id),
  'shift offer': (_) => const ShiftOfferScreen(),
  'check in': (app) => CheckInScreen(app.attendance.todaysShift!),
  'on shift': (_) => const OnShiftScreen(),
  'check out': (_) => const CheckOutScreen(),
  'attendance history': (_) => const AttendanceHistoryScreen(),
  'tasks': (_) => const TasksScreen(),
  'task details': (_) => const TaskDetailsScreen('TSK-0316'),
  'incidents': (_) => const ReportsScreen(ReportKind.incident),
  'incident form': (_) => const ReportFormScreen(ReportKind.incident),
  'incident details': (_) => const ReportDetailsScreen('INC-1041'),
  'hazards': (_) => const ReportsScreen(ReportKind.hazard),
  'hazard form': (_) => const ReportFormScreen(ReportKind.hazard),
  'hazard details': (_) => const ReportDetailsScreen('HAZ-2055'),
  'patrols': (_) => const PatrolsScreen(),
  'sos': (_) => const SosScreen(),
  'messages': (_) => const MessagesScreen(),
  'conversation': (_) => const ConversationScreen('darling-park'),
  'broadcast': (_) => const BroadcastScreen(),
  'notifications': (_) => const NotificationsScreen(),
  'leave': (_) => const LeaveScreen(),
  'requests': (_) => const RequestsScreen(),
  'request details': (_) => const RequestDetailsScreen('REQ-0164'),
  'timesheets': (_) => const TimesheetsScreen(),
  'logs': (_) => const LogsScreen(),
  'new log': (_) => const NewLogScreen(),
  'forms': (_) => const FormsScreen(),
  'visits': (_) => const VisitsScreen(),
  'sites': (_) => const SitesScreen(),
  'more': (_) => const MoreScreen(),
  'profile': (_) => const ProfileScreen(),
  'documents': (_) => const DocumentsScreen(),
  'settings': (_) => const SettingsScreen(),
  'help': (_) => const HelpScreen(),
  'demo controls': (_) => const DemoControlsScreen(),
};

// Keeps the solid test font on purpose. Its glyphs are wider than Public Sans,
// and they show the exact text colour to the contrast check, which would
// otherwise sample blurred edges of thin letters.
void main() {
  Future<void> show(
    WidgetTester tester,
    Widget Function(AppState) build, {
    required Size size,
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    setScreen(tester, size);
    final app = AppState();
    addTearDown(app.dispose);
    await app.attendance.checkInWithGps(app.attendance.todaysShift!);
    await tester.pumpWidget(
      AppScope(
        state: app,
        child: MaterialApp(
          theme: buildHubTheme(brightness),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: build(app),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The tall sizes build the whole page, so an overflow anywhere fails.
  for (final MapEntry(key: name, value: build) in _screens.entries) {
    testWidgets('$name fits a narrow phone, large text and a tablet', (
      tester,
    ) async {
      await show(tester, build, size: const Size(320, 5000));
      await show(tester, build, size: const Size(320, 9000), textScale: 2);
      await show(tester, build, size: const Size(1100, 3000));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('$name meets the accessibility guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final brightness in Brightness.values) {
        await show(
          tester,
          build,
          size: const Size(390, 3500),
          brightness: brightness,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
    });
  }

  testWidgets('the app shell fits small, landscape and tablet screens', (
    tester,
  ) async {
    for (final size in const [
      Size(320, 568),
      Size(740, 360),
      Size(1100, 800),
    ]) {
      setScreen(tester, size);
      await tester.pumpWidget(
        HubApp(key: UniqueKey(), state: AppState()..completeSignIn()),
      );
      await tester.pumpAndSettle();
      for (final tab in ['roster', 'tasks', 'messages', 'more', 'home']) {
        await openTab(tester, tab);
      }
    }
  });
}
