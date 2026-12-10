import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../data/models/journal_entry.dart';
import '../data/repositories/journal_repository.dart';
import '../widgets/common.dart';

/// Plant journal with a filter by crop.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  String _filter = 'all';

  static const _filters = {
    'all': 'All',
    'tomato': 'Tomatoes',
    'cucumber': 'Cucumbers',
    'pepper': 'Peppers',
  };

  (IconData, Color, Color) _style(String type) {
    switch (type) {
      case 'watering':
        return (Icons.water_drop_outlined, SgColors.water, const Color(0xFFD6ECFA));
      case 'feeding':
        return (Icons.eco_outlined, SgColors.leaf, const Color(0xFFDDF3E2));
      case 'pruning':
        return (Icons.content_cut, const Color(0xFF8A5B3E), const Color(0xFFF3E4D2));
      case 'disease':
        return (Icons.bug_report_outlined, SgColors.tomato, SgColors.alertBg);
      default:
        return (Icons.shopping_basket_outlined, const Color(0xFFD98A1E), const Color(0xFFFBEBCF));
    }
  }

  Widget _row(JournalEntry e) {
    final (icon, fg, bg) = _style(e.type);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        CircleAvatar(radius: 21, backgroundColor: bg, child: Icon(icon, color: fg)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.heading,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 15, color: SgColors.dark)),
            if (e.note.isNotEmpty)
              Text(e.note,
                  style: TextStyle(
                      fontSize: 12,
                      color: e.type == 'watering' ? SgColors.leaf : SgColors.mute)),
          ]),
        ),
        Text(fmtTime(e.timestamp),
            style: const TextStyle(fontSize: 12, color: SgColors.mute)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SgPage(
      back: 'Main',
      title: 'Journal',
      showNav: true,
      backdrop: SgBackdrop.teal,
      child: StreamBuilder<List<JournalEntry>>(
        stream: JournalRepository().watchAll(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final list = snap.data!
              .where((e) => _filter == 'all' || e.crop == _filter)
              .toList();
          bool isToday(JournalEntry e) =>
              DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day) == today;
          final todays = list.where(isToday).toList();
          final earlier = list.where((e) => !isToday(e)).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final f in _filters.entries) ...[
                    SgPill(f.value,
                        selected: _filter == f.key,
                        onTap: () => setState(() => _filter = f.key)),
                    const SizedBox(width: 8),
                  ],
                ]),
              ),
              if (todays.isNotEmpty) const SectionLabel('Today'),
              if (todays.isNotEmpty)
                SgCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(children: [for (final e in todays) _row(e)]),
                ),
              if (earlier.isNotEmpty) const SectionLabel('Yesterday and earlier'),
              if (earlier.isNotEmpty)
                SgCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(children: [for (final e in earlier) _row(e)]),
                ),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No records yet.')),
                ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SgColors.forest,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.journalNew),
                child: const Text('+ New record'),
              ),
            ],
          );
        },
      ),
    );
  }
}
