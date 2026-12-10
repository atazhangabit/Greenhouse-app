import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/theme.dart';
import '../data/models/alert_item.dart';
import '../data/repositories/alerts_repository.dart';
import '../widgets/common.dart';

/// Alerts: list from the database. The "no connection" alert is shown as a beige card.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final _repo = AlertsRepository();

  IconData _icon(String type) {
    switch (type) {
      case 'overheat':
        return Icons.warning_amber_rounded;
      case 'dry_soil':
        return Icons.water_drop_outlined;
      case 'soil_hot':
        return Icons.device_thermostat;
      default:
        return Icons.check;
    }
  }

  Widget _row(AlertItem a) {
    final done = a.type == 'done';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: done ? Colors.transparent : SgColors.alertBg,
            borderRadius: BorderRadius.circular(10),
            border: done ? null : Border.all(color: const Color(0xFFE9B3A8)),
          ),
          child: Icon(_icon(a.type), color: done ? SgColors.leaf : SgColors.tomato),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.title.isEmpty ? a.message : a.title,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15, color: SgColors.dark)),
            if (a.title.isNotEmpty)
              Text(a.message, style: const TextStyle(fontSize: 12, color: SgColors.mute)),
            Text(fmtRelative(a.timestamp),
                style: const TextStyle(fontSize: 12, color: SgColors.mute)),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SgPage(
      title: 'Alerts',
      child: StreamBuilder<List<AlertItem>>(
        stream: _repo.watchAll(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final list = snap.data!;
          if (list.isEmpty) {
            return const EmptyView('No alerts.\nSettings → "Load test data".');
          }
          final normal = list.where((a) => a.type != 'offline').toList();
          final offline = list.where((a) => a.type == 'offline').toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              SgCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(children: [for (final a in normal) _row(a)]),
              ),
              for (final a in offline)
                SgCard(
                  color: const Color(0xFFFFF1E3),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(a.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15, color: SgColors.dark)),
                    const SizedBox(height: 4),
                    Text(a.message,
                        style: const TextStyle(fontSize: 13, color: SgColors.mute)),
                  ]),
                ),
            ],
          );
        },
      ),
    );
  }
}
