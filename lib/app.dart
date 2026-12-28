import 'app_state.dart';
import 'core/ui.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/shell/presentation/hub_shell.dart';

class HubApp extends StatefulWidget {
  const HubApp({this.state, super.key});

  /// Lets tests start from a prepared state.
  final AppState? state;

  @override
  State<HubApp> createState() => _HubAppState();
}

class _HubAppState extends State<HubApp> {
  late final AppState _state = widget.state ?? AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: Builder(
        builder: (context) {
          final app = AppScope.of(context);
          return MaterialApp(
            title: 'HUB',
            debugShowCheckedModeBanner: false,
            theme: buildHubTheme(),
            darkTheme: buildHubTheme(Brightness.dark),
            themeMode: app.account.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: app.signedIn
                ? HubShell(key: ObjectKey(app.device))
                : const LoginScreen(),
          );
        },
      ),
    );
  }
}
