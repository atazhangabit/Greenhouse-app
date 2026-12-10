import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/models/plant.dart';
import '../widgets/common.dart';

/// One plant card. The plant arrives as a route argument.
class PlantScreen extends StatelessWidget {
  const PlantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is! Plant) {
      return const SgPage(
        back: 'My garden',
        title: 'Plant',
        showNav: true,
        child: EmptyView('Open a plant from "My garden".'),
      );
    }
    final p = arg;
    return SgPage(
      back: 'My garden',
      title: p.title,
      showNav: true,
      children: [
        SgCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            Text('Count: ${p.count}'),
            Text('Row: ${p.row}'),
            Text('Place: ${p.place == 'greenhouse' ? 'greenhouse' : 'garden bed'}'),
            Text('Status: ${p.growing ? 'grows' : 'planned'}'),
            const SizedBox(height: 6),
            const Text('Next watering: tomorrow 07:00',
                style: TextStyle(color: SgColors.mute)),
          ]),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: SgColors.forest,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.journalNew, arguments: p),
          child: const Text('Write to the journal'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.tasks),
          child: const Text('Water today'),
        ),
      ],
    );
  }
}
