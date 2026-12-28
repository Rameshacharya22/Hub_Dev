import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_dev/app.dart';
import 'package:hub_dev/app_state.dart';
import 'package:material_ui/material_ui.dart';

/// Uses the app's font, so text widths match a real device.
Future<void> loadPublicSans() async {
  final loader = FontLoader('Public Sans');
  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/PublicSans-$weight.ttf'));
  }
  await loader.load();
}

void setScreen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Starts the whole app on a tall phone, so every control is on screen.
Future<AppState> startApp(WidgetTester tester, {bool signedIn = true}) async {
  setScreen(tester, const Size(400, 2600));
  final state = AppState();
  if (signedIn) state.completeSignIn();
  await tester.pumpWidget(HubApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> openTab(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(ValueKey('tab-$name')));
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String label, String option) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
  await tapText(tester, option);
}
