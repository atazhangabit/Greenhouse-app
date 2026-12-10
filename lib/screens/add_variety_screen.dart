import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/repositories/plants_repository.dart';
import '../widgets/common.dart';

/// Add a variety: crop, name, count, place, status.
class AddVarietyScreen extends StatefulWidget {
  const AddVarietyScreen({super.key});

  @override
  State<AddVarietyScreen> createState() => _AddVarietyScreenState();
}

class _AddVarietyScreenState extends State<AddVarietyScreen> {
  final _repo = PlantsRepository();
  final _name = TextEditingController();
  String _crop = 'tomato';
  int _count = 5;
  String _place = 'greenhouse';
  String _status = 'growing';
  bool _saving = false;

  static const _crops = {
    'tomato': 'Tomato',
    'cucumber': 'Cucumber',
    'pepper': 'Pepper',
    'eggplant': 'Eggplant',
    'potato': 'Potato',
    'carrot': 'Carrot',
  };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await _repo.add(
      crop: _crop,
      variety: _name.text.trim().isEmpty ? 'No name' : _name.text.trim(),
      count: _count,
      place: _place,
      status: _status,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SgPage(
      back: 'My site',
      title: 'Add variety',
      showNav: true,
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in _crops.entries)
            SgPill(e.value,
                selected: _crop == e.key, onTap: () => setState(() => _crop = e.key)),
        ]),
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          decoration: const InputDecoration(hintText: "Variety, for example Bull's Heart"),
        ),
        const SizedBox(height: 12),
        SgCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(children: [
            const Expanded(child: Text('Count', style: TextStyle(fontSize: 15))),
            IconButton(
                onPressed: () => setState(() => _count = _count > 1 ? _count - 1 : 1),
                icon: const Icon(Icons.remove_circle_outline)),
            Text('$_count', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            IconButton(
                onPressed: () => setState(() => _count++),
                icon: const Icon(Icons.add_circle_outline)),
          ]),
        ),
        Wrap(spacing: 8, children: [
          SgPill('Greenhouse',
              selected: _place == 'greenhouse',
              onTap: () => setState(() => _place = 'greenhouse')),
          SgPill('Garden bed',
              selected: _place == 'garden', onTap: () => setState(() => _place = 'garden')),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          SgPill('Grows',
              selected: _status == 'growing',
              onTap: () => setState(() => _status = 'growing')),
          SgPill('Planned',
              selected: _status == 'planned',
              onTap: () => setState(() => _status = 'planned')),
        ]),
        const SizedBox(height: 18),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: SgColors.forest,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _saving ? null : _save,
          child: const Text('Save variety'),
        ),
      ],
    );
  }
}
