import 'package:flutter/material.dart';

import '../widgets/common.dart';
import 'alerts_screen.dart';
import 'dashboard_screen.dart';
import 'devices_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// Bottom navigation with 5 tabs: Main, Control, History, Alerts, Settings
/// (same as in Figma). The start tab can be passed as a route argument (int).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _initialised = false;

  static const _pages = <Widget>[
    DashboardScreen(),
    DevicesScreen(),
    HistoryScreen(),
    AlertsScreen(),
    SettingsScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is int && arg >= 0 && arg < _pages.length) _index = arg;
      _initialised = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar:
          SgBottomNav(index: _index, onTap: (i) => setState(() => _index = i)),
    );
  }
}
