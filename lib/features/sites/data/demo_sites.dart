import '../../../core/demo/device_services.dart';
import '../domain/site.dart';

const supervisorName = 'Sarah Chen';
const employeeName = 'Alex Morgan';
const employeeNumber = 'EMP-0108';

const darlingPark = Site(
  code: 'SYD004',
  name: 'Darling Park',
  address: '201 Sussex Street, Sydney NSW 2000',
  point: GeoPoint(-33.872194, 151.2024),
  email: 'darlingpark@hub.example',
  isPrimary: true,
  instructions:
      'Enter via the Sussex Street lobby and report to reception. Read the '
      'previous shift notes before taking over the security desk.',
);

const westfieldSydney = Site(
  code: 'SYD001',
  name: 'Westfield Sydney',
  address: '100 Market Street, Sydney NSW 2000',
  point: GeoPoint(-33.8703, 151.2089),
  email: 'westfield@hub.example',
  instructions: 'Report to the security office before starting.',
);

const portBotany = Site(
  code: 'SYD009',
  name: 'Port Botany',
  address: '1 Example Road, Port Botany NSW 2036 (example)',
  point: GeoPoint(-33.9739, 151.2219),
  email: 'portbotany@hub.example',
  instructions: 'Check in at the gatehouse and wear high-visibility clothing.',
);

const assignedSites = [darlingPark, westfieldSydney, portBotany];
