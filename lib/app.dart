import 'package:material_ui/material_ui.dart';

import 'core/theme/hub_theme.dart';
import 'features/auth/presentation/login_screen.dart';

class HubApp extends StatelessWidget {
  const HubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HUB',
      debugShowCheckedModeBanner: false,
      theme: buildHubTheme(),
      home: const LoginScreen(),
    );
  }
}
