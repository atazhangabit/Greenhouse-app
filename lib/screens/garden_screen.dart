import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/models/plant.dart';
import '../data/repositories/plants_repository.dart';
import '../widgets/common.dart';

/// My garden: all plants with counts.
class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key});

  Widget _stat(String n, String label, Color color) => Expanded(
        child: Column(children: [
          Text(n, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 13, color: SgColors.dark)),
        ]),
      );

  Widget _plantRow(BuildContext context, Plant p) => SgCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => Navigator.pushNamed(context, AppRoutes.plant, arguments: p),
        child: Row(children: [
          Text(p.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(p.title,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${p.count}',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text(p.growing ? 'Grows' : 'Planned',
                style: const TextStyle(fontSize: 11, color: SgColors.mute)),
          ]),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return SgPage(
      back: 'Main',
      title: 'My garden',
      showNav: true,
      child: StreamBuilder<List<Plant>>(
        stream: PlantsRepository().watchAll(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final all = snap.data!;
          final growing = all.where((p) => p.growing).fold(0, (a, p) => a + p.count);
          final planned = all.where((p) => !p.growing).fold(0, (a, p) => a + p.count);
          final greenhouse = all.where((p) => p.place == 'greenhouse').toList();
          final garden = all.where((p) => p.place != 'greenhouse').toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF9CC6A4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  _stat('$growing', 'Grows', SgColors.dark),
                  _stat('$planned', 'Planned', const Color(0xFFD9C200)),
                  _stat('${all.length}', 'Varieties', SgColors.dark),
                ]),
              ),
              const SectionLabel('GreenHouse'),
              for (final p in greenhouse) _plantRow(context, p),
              if (garden.isNotEmpty) const SectionLabel('Garden bed'),
              for (final p in garden) _plantRow(context, p),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SgColors.forest,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.addVariety),
                child: const Text('+ Add variety'),
              ),
            ],
          );
        },
      ),
    );
  }
}
