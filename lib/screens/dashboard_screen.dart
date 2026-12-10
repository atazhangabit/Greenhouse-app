import 'dart:async';

import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../data/models/app_settings.dart';
import '../data/models/energy_reading.dart';
import '../data/models/journal_entry.dart';
import '../data/models/plant.dart';
import '../data/models/reading.dart';
import '../data/models/task_item.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/energy_repository.dart';
import '../data/repositories/journal_repository.dart';
import '../data/repositories/plants_repository.dart';
import '../data/repositories/readings_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/tasks_repository.dart';
import '../widgets/common.dart';
import '../widgets/painters.dart';

/// Main: current values from the database (updates when the data changes).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _readings = ReadingsRepository();
  final _settings = SettingsRepository();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // refresh "Updated N minutes ago" every 30 seconds
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Reading?>(
      stream: _readings.watchLatest(),
      builder: (context, snap) {
        Widget body;
        if (snap.hasError) {
          body = ErrorView(snap.error);
        } else if (snap.connectionState == ConnectionState.waiting) {
          body = const LoadingView();
        } else if (snap.data == null) {
          body = const EmptyView(
              'No data in the database yet.\nSettings → "Load test data".');
        } else {
          body = StreamBuilder<AppSettings>(
            stream: _settings.watch(),
            builder: (context, sSnap) =>
                _content(context, snap.data!, sSnap.data ?? AppSettings.defaults),
          );
        }
        return SgPage(
          eyebrow: "${AuthRepository().displayName}'s Greenhouse",
          title: 'Main',
          trailing: const StatusChip('Online'),
          child: body,
        );
      },
    );
  }

  Widget _content(BuildContext context, Reading r, AppSettings s) {
    final hot = r.tempAir > s.tempMax || r.tempAir < s.tempMin;
    final dry = r.soilMoisture < s.soilMin;
    final wet = r.humidityAir > s.humidityMax;
    final soilHot = r.soilTemp > s.soilTempMax;
    final problem = hot || dry || wet || soilHot;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        SgCard(
          color: problem ? SgColors.alertBg : const Color(0xFFE6F4E8),
          child: Row(children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: problem ? SgColors.tomato : SgColors.leaf,
              child: Icon(problem ? Icons.priority_high : Icons.check,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(problem ? 'Attention' : 'Good',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16, color: SgColors.dark)),
                Text(
                    soilHot
                        ? 'Soil ${r.soilTemp.toStringAsFixed(1)} °C: drip irrigation needed'
                        : 'Updated ${fmtAgo(r.timestamp)} (${fmtTime(r.timestamp)})',
                    style: const TextStyle(fontSize: 12, color: SgColors.mute)),
              ]),
            ),
            const SizedBox(
              width: 70,
              height: 46,
              child: CustomPaint(painter: GreenhousePainter(shelves: 1)),
            ),
          ]),
        ),
        _tiles(r, hot, wet, dry, soilHot),
        const SizedBox(height: 12),
        SgCard(
          color: SgColors.alertBg,
          onTap: () => Navigator.pushNamed(context, AppRoutes.forecast),
          child: Row(children: [
            const Icon(Icons.warning_amber_rounded, color: SgColors.tomato, size: 30),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('Overheating after ~ 2 hours',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: Color(0xFF9B2412), fontSize: 15)),
              Text('Click to see prediction',
                  style: TextStyle(fontSize: 12, color: Color(0xFF9B2412))),
            ]),
          ]),
        ),
        const _TasksCard(),
        const _CardsGrid(),
      ],
    );
  }

  Widget _tiles(Reading r, bool hot, bool wet, bool dry, bool soilHot) {
    return StreamBuilder<EnergyReading?>(
      stream: EnergyRepository().watchLatest(),
      builder: (context, eSnap) {
        final e = eSnap.data;
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: [
            SensorTile(
                label: 'Temperature of AIR',
                value: '${r.tempAir.toStringAsFixed(1)} °C',
                colors: const [Color(0xFFE79A3C), Color(0xFFC97214)],
                alert: hot),
            SensorTile(
                label: 'Humidity of AIR',
                value: '${r.humidityAir.toStringAsFixed(0)} %',
                colors: const [Color(0xFF63B6EC), Color(0xFF2E78C6)],
                alert: wet),
            SensorTile(
                label: 'Soil moisture',
                value: '${r.soilMoisture.toStringAsFixed(0)} %',
                colors: const [Color(0xFF8A5B3E), Color(0xFF5C3A25)],
                alert: dry),
            SensorTile(
                label: 'Illuminance',
                value: '${fmtThousands(r.light)} LX',
                colors: const [Color(0xFF72B7E3), Color(0xFF3F8CC4)]),
            SensorTile(
                label: 'Soil temperature',
                value: '${r.soilTemp.toStringAsFixed(1)} °C',
                colors: const [Color(0xFFA67044), Color(0xFF7A4A26)],
                alert: soilHot),
            SensorTile(
                label: 'Battery',
                value: e == null ? '—' : '${e.batteryPercent.toStringAsFixed(0)} %',
                colors: const [Color(0xFF4FAE6A), Color(0xFF2E7D46)]),
          ],
        );
      },
    );
  }
}

/// First 3 tasks with check boxes (same data as the Tasks screen).
class _TasksCard extends StatelessWidget {
  const _TasksCard();

  @override
  Widget build(BuildContext context) {
    final repo = TasksRepository();
    return StreamBuilder<List<TaskItem>>(
      stream: repo.watchAll(),
      builder: (context, snap) {
        final tasks = (snap.data ?? const <TaskItem>[]).take(3).toList();
        return SgCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(
                child: Text('Tasks',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16, color: SgColors.dark)),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.tasks),
                child: const Text('All >',
                    style: TextStyle(color: SgColors.dark, fontSize: 13)),
              ),
            ]),
            if (snap.hasError)
              Text('${snap.error}', style: const TextStyle(color: SgColors.tomato))
            else if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('No tasks yet.', style: TextStyle(color: SgColors.mute)),
              ),
            for (final t in tasks)
              Row(children: [
                Checkbox(
                  value: t.done,
                  activeColor: SgColors.forest,
                  visualDensity: VisualDensity.compact,
                  onChanged: (v) => repo.setDone(t.id, v ?? false),
                ),
                Expanded(
                  child: Text(t.title,
                      style: TextStyle(
                          fontSize: 16,
                          color: t.done ? SgColors.mute : SgColors.text,
                          decoration: t.done ? TextDecoration.lineThrough : null)),
                ),
              ]),
          ]),
        );
      },
    );
  }
}

/// My garden / My site / Journal / Ask AI / Energy.
class _CardsGrid extends StatelessWidget {
  const _CardsGrid();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Plant>>(
      stream: PlantsRepository().watchAll(),
      builder: (context, pSnap) {
        final plants = pSnap.data ?? const <Plant>[];
        final all = plants.where((p) => p.growing).fold(0, (a, p) => a + p.count);
        final site = plants
            .where((p) => p.growing && p.place == 'greenhouse')
            .fold(0, (a, p) => a + p.count);
        return StreamBuilder<List<JournalEntry>>(
          stream: JournalRepository().watchAll(),
          builder: (context, jSnap) {
            final now = DateTime.now();
            final today = (jSnap.data ?? const <JournalEntry>[])
                .where((e) =>
                    e.timestamp.year == now.year &&
                    e.timestamp.month == now.month &&
                    e.timestamp.day == now.day)
                .length;
            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.9,
              children: [
                MiniCard(
                    title: 'My garden',
                    subtitle: '$all plants',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.garden)),
                MiniCard(
                    title: 'My site',
                    subtitle: '$site grows',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.plot)),
                MiniCard(
                    title: 'Journal',
                    subtitle: '$today recordings today',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.journal)),
                MiniCard(
                    title: 'Ask AI',
                    subtitle: 'Agronomist assistant',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.ai)),
                MiniCard(
                    title: 'Energy',
                    subtitle: 'Wind, solar, thermobox',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.energy)),
              ],
            );
          },
        );
      },
    );
  }
}
