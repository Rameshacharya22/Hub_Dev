import 'package:flutter/services.dart';

import '../../../core/ui.dart';
import '../../attendance/presentation/roster_screen.dart';
import '../../communication/presentation/messages_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../tasks/presentation/tasks_screen.dart';
import 'more_screen.dart';

enum HubTab {
  home('Home', 'nav_home'),
  roster('Roster', 'nav_roster'),
  tasks('Tasks', 'nav_tasks'),
  messages('Messages', 'nav_messages'),
  more('More', 'nav_more');

  const HubTab(this.label, this.icon);
  final String label;
  final String icon;
}

/// Five tabs that each keep their own page history.
class HubShell extends StatefulWidget {
  const HubShell({super.key});

  /// Returns to the first page of [tab] from anywhere inside the shell.
  static void openTab(BuildContext context, HubTab tab) =>
      context.findAncestorStateOfType<_HubShellState>()!._open(tab);

  @override
  State<HubShell> createState() => _HubShellState();
}

class _HubShellState extends State<HubShell> {
  final _navigators = {
    for (final tab in HubTab.values) tab: GlobalKey<NavigatorState>(),
  };
  HubTab _current = HubTab.home;

  void _open(HubTab tab) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _navigators[tab]!.currentState?.popUntil((route) => route.isFirst);
    setState(() => _current = tab);
  }

  Future<void> _handleBack() async {
    if (await _navigators[_current]!.currentState!.maybePop()) return;
    if (!mounted) return;
    if (_current != HubTab.home) {
      setState(() => _current = HubTab.home);
    } else {
      await SystemNavigator.pop();
    }
  }

  Widget _rootOf(HubTab tab) => switch (tab) {
    HubTab.home => const HomeScreen(),
    HubTab.roster => const RosterScreen(),
    HubTab.tasks => const TasksScreen(),
    HubTab.messages => const MessagesScreen(),
    HubTab.more => const MoreScreen(),
  };

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _current.index,
          children: [
            for (final tab in HubTab.values)
              Navigator(
                key: _navigators[tab],
                onGenerateRoute: (_) =>
                    MaterialPageRoute<void>(builder: (_) => _rootOf(tab)),
              ),
          ],
        ),
        bottomNavigationBar: _BottomNavigation(
          current: _current,
          onSelected: _open,
        ),
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({required this.current, required this.onSelected});

  final HubTab current;
  final ValueChanged<HubTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final hub = context.hub;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: hub.surface,
        border: Border(top: BorderSide(color: hub.divider)),
      ),
      child: SafeArea(
        top: false,
        // Five labels must share one row, so cap how far they can grow.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (final tab in HubTab.values)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: tab == current,
                      child: InkWell(
                        key: ValueKey('tab-${tab.name}'),
                        onTap: () => onSelected(tab),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              HubIcon(
                                tab.icon,
                                size: 22,
                                color: tab == current ? hub.accent : hub.muted,
                              ),
                              Text(
                                tab.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodySmall!.copyWith(
                                  color: tab == current
                                      ? hub.accent
                                      : hub.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
