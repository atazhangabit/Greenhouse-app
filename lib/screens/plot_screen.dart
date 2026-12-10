import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/models/plant.dart';
import '../data/repositories/plants_repository.dart';
import '../widgets/common.dart';
import '../widgets/painters.dart';

/// My site: the greenhouse with the number of growing and planned plants.
class PlotScreen extends StatelessWidget {
  const PlotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SgPage(
      back: 'Main',
      title: 'My site',
      showNav: true,
      backdrop: SgBackdrop.teal,
      child: StreamBuilder<List<Plant>>(
        stream: PlantsRepository().watchAll(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final all = snap.data!.where((p) => p.place == 'greenhouse').toList();
          int sum(bool growing) =>
              all.where((p) => p.growing == growing).fold(0, (a, p) => a + p.count);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              SgCard(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  const SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: CustomPaint(painter: GreenhousePainter(shelves: 3)),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: _countButton('Grows ${sum(true)}', SgColors.forest, context),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _countButton('Planned ${sum(false)}', SgColors.gold, context),
                    ),
                  ]),
                ]),
              ),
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

  Widget _countButton(String text, Color color, BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => Navigator.pushNamed(context, AppRoutes.garden),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
        ),
      );
}
