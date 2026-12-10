import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/theme.dart';
import '../data/models/reading.dart';
import '../data/repositories/readings_repository.dart';
import '../widgets/common.dart';
import '../widgets/painters.dart';

/// "No connection" screen with the last known values. Real detection is week 5 (M8).
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SgPage(
      eyebrow: 'Adilets GreenHouse',
      title: 'Main',
      trailing: const StatusChip('Offline', good: false),
      showNav: true,
      child: FutureBuilder<List<Reading>>(
        future: ReadingsRepository().history(days: 1),
        builder: (context, snap) {
          final last = (snap.data != null && snap.data!.isNotEmpty) ? snap.data!.last : null;
          final on = last == null ? '' : 'On ${fmtTime(last.timestamp)}';
          return Stack(children: [
            const Positioned(
              right: 8,
              bottom: 120,
              child: SizedBox(width: 120, height: 120, child: CustomPaint(painter: SunPainter())),
            ),
            Positioned.fill(
              child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              children: [
                SgCard(
                  child: Row(children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFFE3E7E5),
                      child: Icon(Icons.wifi_off, color: SgColors.mute),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('There is no connection to the greenhouse',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: SgColors.dark)),
                        Text(
                            last == null
                                ? 'No data yet'
                                : 'Last data: ${fmtRelative(last.timestamp)}',
                            style: const TextStyle(fontSize: 12, color: SgColors.mute)),
                      ]),
                    ),
                  ]),
                ),
                if (last != null)
                  SgCard(
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.5,
                      children: [
                        SensorTile(
                            label: 'Temperature of AIR',
                            value: '${last.tempAir.toStringAsFixed(1)} °C',
                            note: on,
                            colors: const [],
                            light: true),
                        SensorTile(
                            label: 'Soil temperature',
                            value: '${last.soilTemp.toStringAsFixed(1)} °C',
                            note: on,
                            colors: const [],
                            light: true),
                        SensorTile(
                            label: 'Soil moisture',
                            value: '${last.soilMoisture.toStringAsFixed(0)} %',
                            note: on,
                            colors: const [],
                            light: true),
                        SensorTile(
                            label: 'Illuminance',
                            value: '${fmtThousands(last.light)} lx',
                            note: on,
                            colors: const [],
                            light: true),
                      ],
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                      'The data is outdated. Check the power supply and internet in the greenhouse',
                      style: TextStyle(fontSize: 12, color: SgColors.dark)),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Repeat connection'),
                ),
              ],
            ),
            ),
          ]);
        },
      ),
    );
  }
}
