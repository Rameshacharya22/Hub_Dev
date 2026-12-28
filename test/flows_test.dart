import 'package:flutter_test/flutter_test.dart';
import 'package:hub_dev/core/demo/demo_environment.dart';
import 'package:hub_dev/features/reports/domain/report.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadPublicSans);

  group('sign in', () {
    testWidgets('validates, rejects a wrong password, then signs in', (
      tester,
    ) async {
      final app = await startApp(tester, signedIn: false);
      await tapText(tester, 'Sign in');
      expect(find.text('Enter your work email.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('work-email-field')),
        'alex.morgan@hub.example',
      );
      await tester.enterText(find.byKey(const Key('password-field')), 'wrong');
      await tapText(tester, 'Sign in');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Incorrect email or password'), findsOne);
      expect(app.signedIn, isFalse);

      await tapText(tester, 'Fill in the demo account');
      await tapText(tester, 'Sign in');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Good morning, Alex'), findsOneWidget);
    });

    testWidgets('password reset reaches the end and returns', (tester) async {
      await startApp(tester, signedIn: false);
      await tapText(tester, 'Forgot password?');
      await tester.enterText(
        find.byKey(const Key('recovery-email-field')),
        'alex.morgan@hub.example',
      );
      await tapText(tester, 'Send reset link');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Check your inbox'), findsOneWidget);
      await tapText(tester, 'Open the reset link');
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'NewPassword1');
      await tester.enterText(fields.at(1), 'NewPassword1');
      await tapText(tester, 'Update password');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Password reset complete'), findsOneWidget);
      await tapText(tester, 'Back to sign in');
      expect(find.text('Employee sign in'), findsOneWidget);
    });
  });

  group('attendance', () {
    testWidgets('GPS check-in to check-out updates Home', (tester) async {
      final app = await startApp(tester);
      await tapText(tester, 'View my shift');
      await tapText(tester, 'Start shift / Check in');
      await tapText(tester, 'Check in to shift');
      expect(find.text('You’re on shift'), findsOneWidget);

      app.device.moveClockTo(DateTime(2026, 11, 23, 19));
      await tester.pumpAndSettle();
      await tapText(tester, 'Check out of shift');
      await tapText(tester, 'Check out');
      await tapText(tester, 'Confirm check-out');
      expect(app.attendance.isOnShift, isFalse);

      await openTab(tester, 'home');
      await openTab(tester, 'home');
      expect(find.text('Shift completed'), findsOneWidget);
    });

    testWidgets('away from site, a QR scan still checks in', (tester) async {
      final app = await startApp(tester);
      app.device.location = DemoLocation.away;
      await tapText(tester, 'View my shift');
      await tapText(tester, 'Start shift / Check in');
      await tapText(tester, 'Check in to shift');
      expect(find.text('You’re too far from the site'), findsOneWidget);
      expect(app.attendance.today, isNull);
      await tapText(tester, 'Use site QR instead');
      await tapText(tester, 'Scan site QR');
      expect(find.text('You’re checked in'), findsOneWidget);
    });
  });

  testWidgets('an incident is validated, submitted and listed', (tester) async {
    final app = await startApp(tester);
    await tapText(tester, 'Report incident');
    await tapText(tester, 'Submit incident');
    expect(find.text('Choose an incident type.'), findsOneWidget);
    expect(find.text('Enter a description before submitting.'), findsOneWidget);

    await choose(tester, 'Type *', 'Property damage');
    await choose(tester, 'Severity *', 'High');
    await tester.enterText(
      find.byKey(const Key('report-description')),
      'The glass panel beside reception is cracked.',
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Add photo');
    await tapText(tester, 'Use sample photo');
    await tapText(tester, 'Attach photo');
    expect(find.text('incident-photo.jpg'), findsOneWidget);

    await tapText(tester, 'Submit incident');
    await tapText(tester, 'Submit incident');
    expect(find.text('Reference INC-1042'), findsOneWidget);
    await tapText(tester, 'View incident');
    expect(find.text('Property damage'), findsOneWidget);
    expect(app.reports.ofKind(ReportKind.incident), hasLength(4));
  });

  testWidgets('a hazard needs a location', (tester) async {
    final app = await startApp(tester);
    await tapText(tester, 'Report hazard');
    await tapText(tester, 'Submit hazard');
    expect(find.text('Enter where the hazard is.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('report-location')),
      'Loading dock',
    );
    await choose(tester, 'Category *', 'Obstruction');
    await choose(tester, 'Risk level *', 'Medium');
    await tester.enterText(
      find.byKey(const Key('report-description')),
      'Pallets block the fire exit path.',
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Submit hazard');
    await tapText(tester, 'Submit hazard');
    expect(find.text('Reference HAZ-2056'), findsOneWidget);
    expect(app.reports.ofKind(ReportKind.hazard), hasLength(4));
  });

  testWidgets('a task is completed from its checklist', (tester) async {
    final app = await startApp(tester);
    await openTab(tester, 'tasks');
    await tapText(tester, 'Review visitor access issue');
    await tapText(tester, 'Mark task complete');
    expect(app.tasks.openCount, 3);
    await tapText(tester, 'Confirm access authorization');
    await tapText(tester, 'Record resolution notes');
    await tapText(tester, 'Mark task complete');
    expect(app.tasks.openCount, 2);
  });

  testWidgets('a patrol with a missed checkpoint shows its result', (
    tester,
  ) async {
    await startApp(tester);
    await openTab(tester, 'more');
    await tapText(tester, 'Patrols');
    await tapText(tester, 'View patrol');
    await tapText(tester, 'Start patrol');
    await tapText(tester, 'Scan checkpoint');
    await tapText(tester, 'Can’t scan');
    await tapText(tester, 'Access blocked');
    await tapText(tester, 'Scan checkpoint');
    expect(find.text('Reference PTR-2041'), findsOneWidget);
    expect(find.text('Missed · Access blocked'), findsOneWidget);
  });

  testWidgets('SOS runs to the linked incident', (tester) async {
    await startApp(tester);
    await tapText(tester, 'SOS');
    await tapText(tester, 'Confirm SOS');
    expect(find.text('Emergency active'), findsWidgets);
    expect(find.textContaining('no alert is sent'), findsOneWidget);
    await tapText(tester, 'Simulate supervisor response');
    await tapText(tester, 'Simulate resolution');
    await tapText(tester, 'View linked incident');
    expect(find.text('SOS alert'), findsOneWidget);
  });

  testWidgets('a message appears in its conversation', (tester) async {
    await startApp(tester);
    await openTab(tester, 'messages');
    await tapText(tester, 'Search messages');
    await tester.tap(find.textContaining('Facilities inspection'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('message-field')), 'On my way');
    await tapText(tester, 'Send to Operations team');
    expect(find.text('On my way'), findsOneWidget);
  });

  testWidgets('every More item opens and goes back', (tester) async {
    await startApp(tester);
    await openTab(tester, 'more');
    for (final item in [
      'Attendance',
      'Timesheets',
      'Patrols',
      'Incidents',
      'Hazards',
      'Logs',
      'Forms',
      'Visits',
      'Leave',
      'My requests',
      'Sites',
      'Profile',
      'Documents',
      'Settings',
      'Help and legal',
      'Demo controls',
    ]) {
      await tapText(tester, item);
      expect(find.byTooltip('Back'), findsOneWidget, reason: item);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Reporting'), findsOneWidget, reason: item);
    }
  });

  testWidgets('reset returns to a clean Home', (tester) async {
    final app = await startApp(tester);
    app.tasks.setItem('TSK-0322', 0, done: true);
    await openTab(tester, 'more');
    await tapText(tester, 'Demo controls');
    await tapText(tester, 'Reset sample data');
    await tapText(tester, 'Reset sample data');
    expect(find.text('Good morning, Alex'), findsOneWidget);
    expect(app.tasks.byReference('TSK-0322').doneItems, 0);
  });

  testWidgets('signing out returns to sign in', (tester) async {
    await startApp(tester);
    await openTab(tester, 'more');
    await tapText(tester, 'Sign out');
    await tapText(tester, 'Sign out');
    expect(find.text('Employee sign in'), findsOneWidget);
  });
}
