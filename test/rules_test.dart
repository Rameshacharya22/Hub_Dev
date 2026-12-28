import 'package:flutter_test/flutter_test.dart';
import 'package:hub_dev/app_state.dart';
import 'package:hub_dev/core/demo/demo_environment.dart';
import 'package:hub_dev/core/demo/device_services.dart';
import 'package:hub_dev/features/account/domain/account_controller.dart';
import 'package:hub_dev/features/attendance/domain/attendance_controller.dart';
import 'package:hub_dev/features/attendance/domain/check_in_rules.dart';
import 'package:hub_dev/features/auth/domain/auth_validation.dart';
import 'package:hub_dev/features/patrol/domain/patrol_controller.dart';
import 'package:hub_dev/features/reports/domain/report.dart';
import 'package:hub_dev/features/requests/domain/requests_controller.dart';
import 'package:hub_dev/features/sites/domain/site.dart';
import 'package:hub_dev/features/sos/domain/sos_controller.dart';

void main() {
  late AppState app;
  setUp(() => app = AppState());
  tearDown(() => app.dispose());

  group('GPS check-in', () {
    CheckInProblem? check(double metresNorth, {bool online = true}) {
      final shift = app.attendance.todaysShift!;
      final site = shift.site.point;
      return validateGpsCheckIn(
        shift: shift,
        now: app.device.now,
        online: online,
        reading: LocationReading(
          // One degree of latitude is about 111,195 m on this sphere.
          GeoPoint(site.latitude + metresNorth / 111195, site.longitude),
          accuracyMetres: 10,
        ),
      );
    }

    test('accepts up to the 150 m radius and rejects beyond it', () {
      expect(Site.checkInRadiusMetres, 150);
      expect(check(0), isNull);
      expect(check(149), isNull);
      expect(check(151), CheckInProblem.outsideRadius);
    });

    test('needs a connection', () {
      expect(check(0, online: false), CheckInProblem.offline);
    });

    test('needs location access', () async {
      app.device.location = DemoLocation.off;
      expect(
        await app.attendance.checkInWithGps(app.attendance.todaysShift!),
        CheckInProblem.locationOff,
      );
      expect(app.attendance.today, isNull);
    });

    test('is only open on the day of the shift', () async {
      expect(
        await app.attendance.checkInWithGps(app.attendance.nextShift!),
        CheckInProblem.notToday,
      );
    });

    test('records a shift once', () async {
      final shift = app.attendance.todaysShift!;
      expect(await app.attendance.checkInWithGps(shift), isNull);
      expect(app.attendance.isOnShift, isTrue);
      expect(
        await app.attendance.checkInWithGps(shift),
        CheckInProblem.alreadyRecorded,
      );
    });
  });

  test('QR check-in only accepts the code of the rostered site', () async {
    final shift = app.attendance.todaysShift!;
    app.device.qr = DemoQr.wrong;
    expect(await app.attendance.checkInWithQr(shift), CheckInProblem.wrongCode);
    app.device.qr = DemoQr.matching;
    expect(await app.attendance.checkInWithQr(shift), isNull);
  });

  group('check-out', () {
    setUp(() async {
      await app.attendance.checkInWithGps(app.attendance.todaysShift!);
    });

    test('takes the unpaid break off the net time', () async {
      app.device.moveClockTo(DateTime(2026, 11, 23, 19));
      expect(
        await app.attendance.checkOut(const Duration(minutes: 30)),
        isTrue,
      );
      final record = app.attendance.today!;
      expect(record.isOpen, isFalse);
      expect(record.net.inMinutes, closeTo(11 * 60 + 34, 1));
      expect(record.needsReview, isFalse);
    });

    test('rejects a break longer than the time worked', () async {
      expect(
        await app.attendance.checkOut(const Duration(minutes: 30)),
        isFalse,
      );
      expect(app.attendance.isOnShift, isTrue);
    });

    test('stays on shift when offline', () async {
      app.device.moveClockTo(DateTime(2026, 11, 23, 19));
      app.device.isOnline = false;
      expect(await app.attendance.checkOut(Duration.zero), isFalse);
      expect(app.attendance.isOnShift, isTrue);
    });

    test('away from site is flagged for review', () async {
      app.device.moveClockTo(DateTime(2026, 11, 23, 19));
      app.device.location = DemoLocation.away;
      expect(await app.attendance.checkOut(Duration.zero), isTrue);
      expect(app.attendance.today!.needsReview, isTrue);
    });

    test('signing out of the account does not end the shift', () {
      app
        ..completeSignIn()
        ..signOut();
      expect(app.attendance.isOnShift, isTrue);
    });
  });

  test('a shift offer is answered once and before its deadline', () {
    final before = app.attendance.shifts.length;
    app.attendance
      ..answerOffer(accept: true)
      ..answerOffer(accept: false);
    expect(app.attendance.offerStatus, OfferStatus.accepted);
    expect(app.attendance.shifts, hasLength(before + 1));

    app.resetDemo();
    app.device.moveClockTo(DateTime(2026, 11, 27));
    app.attendance.answerOffer(accept: true);
    expect(app.attendance.offerStatus, OfferStatus.open);
  });

  group('reports', () {
    test('list every missing required field', () {
      final now = app.device.now;
      final draft = ReportDraft(kind: ReportKind.hazard, observedAt: now);
      expect(draft.validate(now).keys, {
        ReportField.site,
        ReportField.location,
        ReportField.category,
        ReportField.level,
        ReportField.description,
      });
    });

    test('reject a future time', () {
      final now = app.device.now;
      final draft = ReportDraft(
        kind: ReportKind.incident,
        observedAt: now.add(const Duration(minutes: 5)),
      );
      expect(draft.validate(now), contains(ReportField.time));
    });

    test('keep the draft offline and submit it once back online', () {
      app.reports.draftFor(ReportKind.incident)
        ..category = 'Other'
        ..level = ReportLevel.low
        ..description = 'Loose tile beside the lift.';
      app.device.isOnline = false;
      expect(app.reports.submit(ReportKind.incident), isNull);
      expect(app.reports.draftFor(ReportKind.incident).category, 'Other');

      app.device.isOnline = true;
      final report = app.reports.submit(ReportKind.incident)!;
      expect(report.reference, 'INC-1042');
      expect(app.reports.ofKind(ReportKind.incident).first, report);
      expect(app.reports.draftFor(ReportKind.incident).category, isNull);
    });
  });

  test('a task needs its whole checklist before completion', () {
    const reference = 'TSK-0316';
    expect(app.tasks.complete(reference), isFalse);
    app.tasks
      ..setItem(reference, 1, done: true)
      ..setItem(reference, 2, done: true);
    expect(app.tasks.complete(reference), isTrue);
    expect(app.tasks.openCount, 2);
  });

  test('a patrol records scans, misses and a fresh start', () async {
    final patrol = app.patrol..start();
    app.device.qr = DemoQr.wrong;
    expect(await patrol.scanCurrent(), isFalse);
    expect(patrol.currentIndex, 0);

    app.device.qr = DemoQr.matching;
    expect(await patrol.scanCurrent(), isTrue);
    expect(patrol.reference, isNull);
    patrol.missCurrent(MissedReason.qrDamaged);
    await patrol.scanCurrent();
    expect(patrol.reference, 'PTR-2041');
    expect(patrol.missedCount, 1);

    patrol.start();
    expect(patrol.results, isEmpty);
  });

  test('SOS moves in order and links one incident', () {
    final sos = app.sos..simulateResolution();
    expect(sos.stage, SosStage.idle);
    sos
      ..raise()
      ..simulateResolution();
    expect(sos.stage, SosStage.active);
    sos
      ..simulateAcknowledgement()
      ..simulateResolution()
      ..simulateResolution();
    expect(sos.stage, SosStage.resolved);
    expect(sos.incidentReference, 'INC-1042');
    expect(app.reports.ofKind(ReportKind.incident), hasLength(4));
  });

  group('requests', () {
    test('leave checks dates, balance and overlap', () {
      String? check(DateTime from, DateTime to) =>
          app.requests.validateLeave(from, to);
      expect(workingDays(DateTime(2026, 12, 11), DateTime(2026, 12, 14)), 2);
      expect(check(DateTime(2026, 12, 14), DateTime(2026, 12, 15)), isNull);
      expect(check(DateTime(2026, 12, 15), DateTime(2026, 12, 14)), isNotNull);
      expect(check(DateTime(2026, 12, 12), DateTime(2026, 12, 13)), isNotNull);
      expect(check(DateTime(2026, 12, 14), DateTime(2027, 1, 14)), isNotNull);
      expect(check(DateTime(2026, 12, 10), DateTime(2026, 12, 11)), isNotNull);
      app.requests.withdraw('LV-0094');
      expect(check(DateTime(2026, 12, 10), DateTime(2026, 12, 11)), isNull);
    });

    test('additional hours can touch but not overlap', () {
      String? check(int fromMinute, int toMinute) =>
          app.requests.validateAdditionalHours(
            DateTime(2026, 11, 20, 19, fromMinute),
            DateTime(2026, 11, 20, 19, toMinute),
          );
      expect(check(30, 45), isNull);
      expect(check(15, 45), isNotNull);
      expect(check(45, 45), isNotNull);
    });
  });

  test('blank and offline messages are not sent', () {
    expect(app.messages.send('operations', '   '), isFalse);
    app.device.isOnline = false;
    expect(app.messages.send('operations', 'Hello'), isFalse);
    expect(app.messages.byId('operations').messages, hasLength(1));
  });

  test('form fields are validated', () {
    expect(validateNewPassword('short'), isNotNull);
    expect(validateNewPassword('long enough'), isNull);
    expect(validatePhone('+61 400 000 108'), isNull);
    expect(validatePhone('phone'), isNotNull);
  });
}
