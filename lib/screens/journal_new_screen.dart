import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/models/plant.dart';
import '../data/repositories/journal_repository.dart';
import '../data/repositories/plants_repository.dart';
import '../widgets/common.dart';

/// New journal record: type, plant, note.
class JournalNewScreen extends StatefulWidget {
  const JournalNewScreen({super.key});

  @override
  State<JournalNewScreen> createState() => _JournalNewScreenState();
}

class _JournalNewScreenState extends State<JournalNewScreen> {
  final _plants = PlantsRepository();
  final _journal = JournalRepository();
  final _note = TextEditingController();
  String _type = 'watering';
  String? _plantId;
  bool _saving = false;

  static const _types = {
    'watering': 'Watering',
    'feeding': 'Fertilizers',
    'pruning': 'Cutting',
    'disease': 'Disease',
    'harvest': 'Harvest',
  };

  static const _plural = {
    'tomato': 'tomatoes',
    'cucumber': 'cucumbers',
    'pepper': 'peppers',
    'eggplant': 'eggplants',
    'potato': 'potatoes',
    'carrot': 'carrots',
  };

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _heading(Plant p) {
    final name = _types[_type] ?? _type;
    if (_type == 'watering' || _type == 'feeding') {
      return '$name ${_plural[p.crop] ?? p.crop}';
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (_plantId == null && arg is Plant) _plantId = arg.id;
    return SgPage(
      back: 'Journal',
      title: 'New record',
      showNav: true,
      child: StreamBuilder<List<Plant>>(
        stream: _plants.watchAll(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final plants = snap.data!;
          if (plants.isEmpty) return const EmptyView('Add plants first.');
          _plantId ??= plants.first.id;
          final chosen = plants.firstWhere((p) => p.id == _plantId, orElse: () => plants.first);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final e in _types.entries)
                  SgPill(e.value,
                      selected: _type == e.key,
                      onTap: () => setState(() => _type = e.key)),
              ]),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: chosen.id,
                decoration: const InputDecoration(hintText: 'Plant'),
                items: [
                  for (final p in plants)
                    DropdownMenuItem(value: p.id, child: Text(p.title)),
                ],
                onChanged: (v) => setState(() => _plantId = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                decoration: const InputDecoration(hintText: 'Note'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SgColors.forest,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saving
                    ? null
                    : () async {
                        setState(() => _saving = true);
                        await _journal.add(
                          plantId: chosen.id,
                          plantTitle: chosen.title,
                          crop: chosen.crop,
                          title: _heading(chosen),
                          type: _type,
                          note: _note.text.trim(),
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                child: const Text('Save record'),
              ),
            ],
          );
        },
      ),
    );
  }
}
