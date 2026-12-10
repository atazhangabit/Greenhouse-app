import 'package:flutter/material.dart';

import '../screens/add_variety_screen.dart';
import '../screens/ai_screen.dart';
import '../screens/alerts_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/devices_screen.dart';
import '../screens/energy_screen.dart';
import '../screens/forecast_screen.dart';
import '../screens/garden_screen.dart';
import '../screens/helper_screen.dart';
import '../screens/helper_view_screen.dart';
import '../screens/history_screen.dart';
import '../screens/home_shell.dart';
import '../screens/journal_new_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/login_screen.dart';
import '../screens/offline_screen.dart';
import '../screens/plant_screen.dart';
import '../screens/plot_screen.dart';
import '../screens/register_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tasks_screen.dart';

/// All screen names in one place (matches the Figma frames).
class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const home = '/home'; // tabs: dashboard, devices, history, alerts, settings
  static const dashboard = '/dashboard';
  static const devices = '/devices';
  static const history = '/history';
  static const alerts = '/alerts';
  static const settings = '/settings';
  static const forecast = '/forecast';
  static const offline = '/offline';
  static const helper = '/helper';
  static const helperView = '/helper-view';
  static const plot = '/plot';
  static const addVariety = '/add-variety';
  static const plant = '/plant';
  static const journal = '/journal';
  static const journalNew = '/journal-new';
  static const tasks = '/tasks';
  static const garden = '/garden';
  static const ai = '/ai';
  static const energy = '/energy';
}

final Map<String, WidgetBuilder> appRoutes = {
  AppRoutes.login: (_) => const LoginScreen(),
  AppRoutes.register: (_) => const RegisterScreen(),
  AppRoutes.home: (_) => const HomeShell(),
  AppRoutes.dashboard: (_) => const DashboardScreen(),
  AppRoutes.devices: (_) => const DevicesScreen(),
  AppRoutes.history: (_) => const HistoryScreen(),
  AppRoutes.alerts: (_) => const AlertsScreen(),
  AppRoutes.settings: (_) => const SettingsScreen(),
  AppRoutes.forecast: (_) => const ForecastScreen(),
  AppRoutes.offline: (_) => const OfflineScreen(),
  AppRoutes.helper: (_) => const HelperScreen(),
  AppRoutes.helperView: (_) => const HelperViewScreen(),
  AppRoutes.plot: (_) => const PlotScreen(),
  AppRoutes.addVariety: (_) => const AddVarietyScreen(),
  AppRoutes.plant: (_) => const PlantScreen(),
  AppRoutes.journal: (_) => const JournalScreen(),
  AppRoutes.journalNew: (_) => const JournalNewScreen(),
  AppRoutes.tasks: (_) => const TasksScreen(),
  AppRoutes.garden: (_) => const GardenScreen(),
  AppRoutes.ai: (_) => const AiScreen(),
  AppRoutes.energy: (_) => const EnergyScreen(),
};
