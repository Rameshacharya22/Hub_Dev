import '../../sites/data/demo_sites.dart';
import '../domain/report.dart';

DateTime _at(int day, int hour, int minute) =>
    DateTime(2026, 11, day, hour, minute);

List<Report> demoReports() => [
  Report(
    kind: ReportKind.incident,
    reference: 'INC-1041',
    title: 'Restricted door unsecured',
    site: darlingPark,
    level: ReportLevel.high,
    status: ReportStatus.inProgress,
    observedAt: _at(22, 18, 42),
    reportedBy: employeeName,
    assignedTo: supervisorName,
    description:
        'The B1 service corridor door was found unsecured during an access '
        'check. The latch did not fully engage. No unauthorized person was '
        'observed.',
    immediateAction:
        'The area is secured and access is supervised while facilities inspect '
        'the door. No injuries or property loss reported.',
    photoName: 'restricted-door-b1.jpg',
    updates: [
      ReportUpdate(_at(22, 18, 42), employeeName, 'Incident reported'),
      ReportUpdate(
        _at(22, 18, 45),
        supervisorName,
        'Accepted ownership; contacted facilities',
      ),
      ReportUpdate(
        _at(22, 18, 51),
        employeeName,
        'Supervised access put in place',
      ),
    ],
  ),
  Report(
    kind: ReportKind.incident,
    reference: 'INC-1036',
    title: 'Damaged entry sensor',
    site: darlingPark,
    level: ReportLevel.medium,
    status: ReportStatus.inProgress,
    observedAt: _at(22, 16, 5),
    reportedBy: employeeName,
    assignedTo: supervisorName,
    description: 'The lobby entry sensor does not respond to access cards.',
    immediateAction: 'Reception is letting staff in and checking cards.',
    updates: [ReportUpdate(_at(22, 16, 5), employeeName, 'Incident reported')],
  ),
  Report(
    kind: ReportKind.incident,
    reference: 'INC-1033',
    title: 'Visitor badge not returned',
    site: darlingPark,
    level: ReportLevel.low,
    status: ReportStatus.resolved,
    observedAt: _at(21, 10, 15),
    reportedBy: employeeName,
    assignedTo: supervisorName,
    description: 'A visitor left the building without returning a day badge.',
    updates: [
      ReportUpdate(_at(21, 10, 15), employeeName, 'Incident reported'),
      ReportUpdate(_at(21, 14, 30), supervisorName, 'Badge cancelled; closed'),
    ],
  ),
  Report(
    kind: ReportKind.hazard,
    reference: 'HAZ-2055',
    title: 'Wet floor · Loading dock',
    site: portBotany,
    location: 'Loading bay 3',
    level: ReportLevel.medium,
    status: ReportStatus.inProgress,
    observedAt: _at(23, 5, 25),
    reportedBy: 'James Wilson',
    assignedTo: 'Olivia Martin',
    description:
        'Water was found beside the pedestrian route at loading bay 3 after a '
        'delivery. The wet surface presents a slip risk.',
    immediateAction:
        'Cones are in place and pedestrians are using the marked alternate '
        'route.',
    photoName: 'loading-dock-wet-floor.jpg',
    updates: [
      ReportUpdate(_at(23, 5, 25), 'James Wilson', 'Reported wet floor'),
      ReportUpdate(
        _at(23, 5, 32),
        'Olivia Martin',
        'Assigned cleaning; inspection to follow',
      ),
    ],
  ),
  Report(
    kind: ReportKind.hazard,
    reference: 'HAZ-2053',
    title: 'Obstructed walkway',
    site: darlingPark,
    location: 'Level 1 walkway',
    level: ReportLevel.medium,
    status: ReportStatus.assigned,
    observedAt: _at(22, 16, 30),
    reportedBy: 'Grace Turner',
    assignedTo: supervisorName,
    description: 'Delivery pallets are blocking half of the walkway.',
    updates: [ReportUpdate(_at(22, 16, 30), 'Grace Turner', 'Hazard reported')],
  ),
  Report(
    kind: ReportKind.hazard,
    reference: 'HAZ-2051',
    title: 'Damaged handrail',
    site: portBotany,
    location: 'Gatehouse stairs',
    level: ReportLevel.high,
    status: ReportStatus.escalated,
    observedAt: _at(22, 11, 20),
    reportedBy: 'James Wilson',
    assignedTo: 'Olivia Martin',
    description: 'The handrail on the gatehouse stairs is loose at the top.',
    updates: [ReportUpdate(_at(22, 11, 20), 'James Wilson', 'Hazard reported')],
  ),
];
