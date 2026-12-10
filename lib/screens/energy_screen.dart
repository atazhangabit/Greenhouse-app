import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/theme.dart';
import '../data/models/energy_reading.dart';
import '../data/repositories/energy_repository.dart';
import '../widgets/common.dart';

/// Energy: the wind generator powers the lighting, the solar battery powers the
/// thermobox (electric heater). Values come from the database.
class EnergyScreen extends StatelessWidget {
  const EnergyScreen({super.key});

  Widget _row(IconData icon, String title, String sub, String value) {
    return SgCard(
      child: Row(children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: SgColors.waterLight,
          child: Icon(icon, color: SgColors.dark),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15, color: SgColors.dark)),
            Text(sub, style: const TextStyle(fontSize: 12, color: SgColors.mute)),
          ]),
        ),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 18, color: SgColors.dark)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SgPage(
      back: 'Main',
      title: 'Energy',
      showNav: true,
      child: StreamBuilder<EnergyReading?>(
        stream: EnergyRepository().watchLatest(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (snap.connectionState == ConnectionState.waiting) return const LoadingView();
          final e = snap.data;
          if (e == null) {
            return const EmptyView('No energy data.\nSettings → "Load test data".');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                child: Text('Updated at ${fmtTime(e.timestamp)}',
                    style: const TextStyle(fontSize: 12, color: SgColors.dark)),
              ),
              _row(Icons.air, 'Wind generator', 'powers the lighting',
                  '${e.windPowerW.toStringAsFixed(0)} W'),
              _row(Icons.wb_sunny_outlined, 'Solar battery', 'powers the thermobox (heater)',
                  '${e.solarPowerW.toStringAsFixed(0)} W'),
              SgCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Expanded(
                      child: Text('Battery charge',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, color: SgColors.dark)),
                    ),
                    Text('${e.batteryPercent.toStringAsFixed(0)} %',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (e.batteryPercent / 100).clamp(0.0, 1.0),
                      minHeight: 10,
                      color: SgColors.leaf,
                      backgroundColor: const Color(0xFFE6ECE8),
                    ),
                  ),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}
