import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/theme.dart';
import '../data/repositories/devices_repository.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

/// Forecast "Overheating after ~2 hours". Static values this week; a real
/// forecast from the history is built in week 5.
class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  Future<void> _openWindow(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    String msg = 'Window opened';
    try {
      await DevicesRepository().setState('exhaust_vent', true);
    } catch (e) {
      msg = 'Error: $e';
    }
    messenger.showSnackBar(SnackBar(content: Text(msg)));
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final at = fmtTime(DateTime.now().add(const Duration(hours: 2)));
    return SgPage(
      back: 'Main',
      title: 'Overheating after ~2 hours',
      showNav: true,
      children: [
        SgCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SgLineChart(
              values: [29.5, 30, 30.6, 31, 31.4, 33.4, 35.4, 37.4],
              labels: ['', '', '', '', 'now', '', '', '+2 h'],
              threshold: 35,
              forecastFrom: 4,
              height: 150,
            ),
            const SizedBox(height: 8),
            const Text('The temperature is rising by 2 °C per hour.',
                style: TextStyle(fontSize: 12, color: SgColors.mute)),
            Text('The threshold of 35 will be exceeded at $at.',
                style: const TextStyle(fontSize: 12, color: SgColors.mute)),
          ]),
        ),
        const SectionLabel('What to do'),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: SgColors.orange,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => _openWindow(context),
          child: const Text('Open window'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Not now'),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(6, 12, 6, 0),
          child: Text(
              'In Auto mode, Super Grow will open the window itself 30 minutes before the threshold.',
              style: TextStyle(fontSize: 12, color: SgColors.dark)),
        ),
      ],
    );
  }
}
