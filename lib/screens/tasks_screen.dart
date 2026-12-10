import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/models/task_item.dart';
import '../data/repositories/tasks_repository.dart';
import '../widgets/common.dart';

/// Today's tasks with a progress bar. Ticking a task strikes the text out
/// (animated) and updates the progress bar and the database.
class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  IconData _icon(String title) {
    final t = title.toLowerCase();
    if (t.contains('water')) return Icons.water_drop_outlined;
    if (t.contains('window') || t.contains('vent')) return Icons.window;
    if (t.contains('fertil') || t.contains('feed')) return Icons.eco_outlined;
    if (t.contains('insect') || t.contains('pest')) return Icons.bug_report_outlined;
    return Icons.task_alt;
  }

  Future<void> _addTask(BuildContext context, TasksRepository repo) async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'For example: Water peppers'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Add')),
        ],
      ),
    );
    if (title != null && title.isNotEmpty) {
      await repo.add(title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = TasksRepository();
    return SgPage(
      title: 'Tasks',
      backdrop: SgBackdrop.teal,
      showNav: true,
      child: StreamBuilder<List<TaskItem>>(
        stream: repo.watchAll(),
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const LoadingView();
          final tasks = snap.data!;
          final done = tasks.where((t) => t.done).length;
          final progress = tasks.isEmpty ? 0.0 : done / tasks.length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
            children: [
              SgCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: Text('Completed $done / ${tasks.length}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: SgColors.dark)),
                    ),
                    Text('${(progress * 100).round()}%',
                        style: const TextStyle(color: SgColors.dark)),
                  ]),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 400),
                      builder: (context, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 10,
                        color: const Color(0xFF2F5D45),
                        backgroundColor: const Color(0xFFE6ECE8),
                      ),
                    ),
                  ),
                ]),
              ),
              SgCard(
                padding: const EdgeInsets.all(8),
                child: Column(children: [
                  for (final t in tasks)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
                      decoration: BoxDecoration(
                        color: SgColors.waterLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(children: [
                        Icon(_icon(t.title), color: SgColors.dark, size: 22),
                        const SizedBox(width: 12),
                        Expanded(child: _StrikeText(t.title, t.done)),
                        Checkbox(
                          value: t.done,
                          activeColor: const Color(0xFF2F5D45),
                          onChanged: (v) => repo.setDone(t.id, v ?? false),
                        ),
                      ]),
                    ),
                  if (tasks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No tasks for today.'),
                    ),
                ]),
              ),
              OutlinedButton(
                onPressed: () => _addTask(context, repo),
                child: const Text('+ Add task'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Text with a line that grows across it when the task is done.
class _StrikeText extends StatelessWidget {
  final String text;
  final bool done;
  const _StrikeText(this.text, this.done);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IntrinsicWidth(
        child: Stack(alignment: Alignment.centerLeft, children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
                fontSize: 16, color: done ? SgColors.mute : SgColors.text),
            child: Text(text),
          ),
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: done ? 1 : 0),
              duration: const Duration(milliseconds: 350),
              builder: (context, v, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: v,
                  child: Container(height: 2, color: SgColors.mute),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
