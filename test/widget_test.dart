import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hub_dev/app.dart';

void main() {
  testWidgets('shows employee sign-in content', (tester) async {
    await tester.pumpWidget(const HubApp());

    expect(find.text('Your workday, connected.'), findsOneWidget);
    expect(find.text('Employee sign in'), findsOneWidget);
    expect(find.text('Need access?'), findsOneWidget);
    expect(find.text('Alex Morgan · EMP-0108'), findsOneWidget);
  });

  testWidgets('validates sign-in fields before attempting authentication', (
    tester,
  ) async {
    await tester.pumpWidget(const HubApp());
    final signInButton = find.widgetWithText(ElevatedButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter your work email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(find.textContaining('No credentials were sent.'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('work-email-field')),
      'not-an-email',
    );
    await tester.enterText(find.byKey(const Key('password-field')), 'password');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid work email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsNothing);
    expect(find.textContaining('No credentials were sent.'), findsNothing);
  });

  testWidgets('does not simulate sign-in when authentication is unconfigured', (
    tester,
  ) async {
    await tester.pumpWidget(const HubApp());
    await tester.enterText(
      find.byKey(const Key('work-email-field')),
      'employee@example.com',
    );
    await tester.enterText(find.byKey(const Key('password-field')), 'password');
    final signInButton = find.widgetWithText(ElevatedButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Sign-in is not connected yet. No credentials were sent.'),
      findsOneWidget,
    );
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await tester.pumpWidget(const HubApp());
    final passwordField = find.byKey(const Key('password-field'));

    final editableText = find.descendant(
      of: passwordField,
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(editableText).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<TextField>(editableText).obscureText, isFalse);
  });

  testWidgets('opens password recovery and can return to sign in', (
    tester,
  ) async {
    await tester.pumpWidget(const HubApp());
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset your password'), findsOneWidget);
    expect(find.text('Send reset instructions'), findsOneWidget);

    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Employee sign in'), findsOneWidget);
  });

  testWidgets('does not report password recovery success without a backend', (
    tester,
  ) async {
    await tester.pumpWidget(const HubApp());
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('recovery-email-field')),
      'employee@example.com',
    );
    await tester.tap(find.text('Send reset instructions'));
    await tester.pumpAndSettle();

    expect(
      find.text('Password recovery is not connected yet. No request was sent.'),
      findsOneWidget,
    );
  });
}
