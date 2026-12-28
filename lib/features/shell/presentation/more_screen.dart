import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../account/presentation/demo_controls_screen.dart';
import '../../account/presentation/documents_screen.dart';
import '../../account/presentation/help_screen.dart';
import '../../account/presentation/profile_screen.dart';
import '../../account/presentation/settings_screen.dart';
import '../../attendance/presentation/attendance_history_screen.dart';
import '../../patrol/presentation/patrols_screen.dart';
import '../../records/presentation/forms_screen.dart';
import '../../records/presentation/logs_screen.dart';
import '../../records/presentation/visits_screen.dart';
import '../../reports/domain/report.dart';
import '../../reports/presentation/reports_screen.dart';
import '../../requests/presentation/leave_screen.dart';
import '../../requests/presentation/requests_screen.dart';
import '../../requests/presentation/timesheets_screen.dart';
import '../../sites/presentation/sites_screen.dart';
import 'hub_shell.dart';

Future<void> signOutWithConfirmation(BuildContext context) async {
  final app = AppScope.read(context);
  final confirmed = await confirmAction(
    context,
    title: 'Sign out of HUB?',
    message: app.attendance.isOnShift
        ? 'You’re still on shift. Signing out of the app does not check you '
              'out of your shift.'
        : 'You’ll need your work email and password to sign in again.',
    confirmLabel: 'Sign out',
  );
  if (confirmed) app.signOut();
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    VoidCallback open(Widget page) =>
        () => push(context, page);

    return HubPage(
      header: 'More',
      children: [
        MenuGroup(
          title: 'Work',
          items: {
            'Attendance': open(const AttendanceHistoryScreen()),
            'Timesheets': open(const TimesheetsScreen()),
            'Tasks': () => HubShell.openTab(context, HubTab.tasks),
            'Patrols': open(const PatrolsScreen()),
          },
        ),
        MenuGroup(
          title: 'Reporting',
          items: {
            'Incidents': open(const ReportsScreen(ReportKind.incident)),
            'Hazards': open(const ReportsScreen(ReportKind.hazard)),
            'Logs': open(const LogsScreen()),
            'Forms': open(const FormsScreen()),
            'Visits': open(const VisitsScreen()),
          },
        ),
        MenuGroup(
          title: 'Requests',
          items: {
            'Leave': open(const LeaveScreen()),
            'My requests': open(const RequestsScreen()),
          },
        ),
        MenuGroup(
          title: 'Account',
          items: {
            'Sites': open(const SitesScreen()),
            'Profile': open(const ProfileScreen()),
            'Documents': open(const DocumentsScreen()),
            'Settings': open(const SettingsScreen()),
            'Help and legal': open(const HelpScreen()),
          },
        ),
        MenuGroup(
          title: 'Demo',
          items: {'Demo controls': open(const DemoControlsScreen())},
        ),
        SecondaryButton(
          'Sign out',
          onPressed: () => signOutWithConfirmation(context),
        ),
      ],
    );
  }
}
