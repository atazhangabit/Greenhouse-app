import 'dart:math';

import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/theme.dart';
import '../data/models/app_settings.dart';
import '../data/models/reading.dart';
import '../data/repositories/readings_repository.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

/// History: charts for the last days built from the database.
/// (A period choice day/week is added in week 5.)
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _repo = ReadingsRepository();
  late Future<List<Reading>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.history(days: 7);
  }

  @override
  Widget build(BuildContext context) {
    return SgPage(
      title: 'History',
      trailing: IconButton(
        icon: const Icon(Icons.refresh, color: SgColors.dark),
        onPressed: () => setState(() => _future = _repo.history(days: 7)),
      ),
      child: FutureBuilder<List<Reading>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final all = snap.data!;
          if (all.isEmpty) {
            return const EmptyView('No data for 7 days.\nSettings → "Load test data".');
          }
          return _charts(all);
        },
      ),
    );
  }

  Widget _charts(List<Reading> all) {
    const s = AppSettings.defaults;
    // one value per day
    final byDay = <String, List<Reading>>{};
    for (final r in all) {
      byDay.putIfAbsent('${r.timestamp.year}-${r.timestamp.month}-${r.timestamp.day}', () => []).add(r);
    }
    final days = byDay.values.toList();
    final labels = <String>[
      for (int i = 0; i < days.length; i++)
        i.isEven ? weekdayShort[(days[i].first.timestamp.weekday - 1) % 7] : ''
    ];
    double avg(Iterable<double> v) => v.reduce((a, b) => a + b) / v.length;

    final temp = [for (final d in days) avg(d.map((r) => r.tempAir))];
    final soil = [for (final d in days) d.map((r) => r.soilMoisture).reduce(min)];
    final soilT = [for (final d in days) d.map((r) => r.soilTemp).reduce(max)];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
      children: [
        _chartCard('Temperature, °C', 'average ${avg(temp).toStringAsFixed(0)}', temp, labels,
            s.tempMax, null),
        _chartCard('Soil moisture, %', 'minimum ${soil.reduce(min).toStringAsFixed(0)}', soil,
            labels, s.soilMin,
            'The dotted line is the threshold. Below it, the plants did not have enough water.'),
        _chartCard('Soil temperature, °C', 'maximum ${soilT.reduce(max).toStringAsFixed(0)}',
            soilT, labels, s.soilTempMax,
            'Above the dotted line the drip irrigation runs for 2–3 minutes.'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text('${all.length} readings for the last 7 days',
              style: const TextStyle(fontSize: 12, color: SgColors.dark)),
        ),
      ],
    );
  }

  Widget _chartCard(String title, String note, List<double> values, List<String> labels,
      double threshold, String? caption) {
    return SgCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15, color: SgColors.dark)),
          ),
          Text(note, style: const TextStyle(fontSize: 12, color: SgColors.mute)),
        ]),
        const SizedBox(height: 8),
        SgLineChart(values: values, labels: labels, threshold: threshold, height: 120),
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(caption, style: const TextStyle(fontSize: 11, color: SgColors.mute)),
          ),
      ]),
    );
  }
}
