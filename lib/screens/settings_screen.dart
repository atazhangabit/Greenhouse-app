import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/models/app_settings.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/seed_service.dart';
import '../data/repositories/settings_repository.dart';
import '../widgets/common.dart';

/// Settings: shows values from the database.
/// Editing and saving settings is built in week 5 (M7).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _repo = SettingsRepository();
  bool _seeding = false;

  Future<void> _seed() async {
    setState(() => _seeding = true);
    String msg = 'Test data loaded';
    try {
      await SeedService().run();
    } catch (e) {
      msg = 'Error: $e';
    }
    if (!mounted) return;
    setState(() => _seeding = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _row(String label, String value, {VoidCallback? onTap}) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
            Text(value,
                style: const TextStyle(fontWeight: FontWeight.w800, color: SgColors.dark)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SgPage(
      title: 'Settings',
      child: StreamBuilder<AppSettings>(
        stream: _repo.watch(),
        builder: (context, snap) {
          final s = snap.data ?? AppSettings.defaults;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              if (snap.hasError)
                SgCard(
                  color: SgColors.alertBg,
                  child: Text('Could not load settings: ${snap.error}',
                      style: const TextStyle(color: SgColors.tomato, fontSize: 12)),
                ),
              const SectionLabel('Thresholds'),
              SgCard(
                child: Column(children: [
                  _row('Maximum temperature', '${s.tempMax.toStringAsFixed(0)} °C'),
                  _row('Minimum temperature', '${s.tempMin.toStringAsFixed(0)} °C'),
                  _row('Minimum soil moisture', '${s.soilMin.toStringAsFixed(0)} %'),
                  _row('Duration of watering', '${s.irrigationMinutes} min'),
                  _row('Soil temperature for drip watering',
                      'above ${s.soilTempMax.toStringAsFixed(0)} °C'),
                  _row('Drip watering runs', '${s.dripMinMinutes}–${s.dripMaxMinutes} min'),
                  _row('Thermobox keeps', '${s.thermoTarget.toStringAsFixed(0)} °C'),
                ]),
              ),
              const SectionLabel('Schedule and view'),
              SgCard(
                child: Column(children: [
                  _row('Account', AuthRepository().user?.email ?? '-'),
                  _row('Scheduled watering', s.irrigationTime),
                  _row('Units', s.units == 'C' ? '°C' : '°F'),
                  _row('Language', s.language == 'ru' ? 'Русский' : 'English'),
                  _row('Assistant', s.helperEnabled ? 'Wife >' : 'Off >',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.helper)),
                  _row('Connection lost (demo)', '>',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.offline)),
                ]),
              ),
              ElevatedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Editing and saving settings comes in week 5'))),
                child: const Text('Save'),
              ),
              const SectionLabel('For development'),
              OutlinedButton.icon(
                onPressed: _seeding ? null : _seed,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(_seeding ? 'Loading...' : 'Load test data'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  String msg = 'New reading added: watch the Main screen';
                  try {
                    await SeedService().addReading();
                  } catch (e) {
                    msg = 'Error: $e';
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                  }
                },
                icon: const Icon(Icons.add_chart),
                label: const Text('Add a new reading now'),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(6, 6, 6, 0),
                child: Text(
                    'Test data replaces the data of THIS account: 7 days of readings, devices, settings, plants.',
                    style: TextStyle(fontSize: 12, color: SgColors.dark)),
              ),
              TextButton(
                onPressed: () async {
                  await AuthRepository().signOut();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
                  }
                },
                child: const Text('Log out', style: TextStyle(color: SgColors.dark)),
              ),
            ],
          );
        },
      ),
    );
  }
}
