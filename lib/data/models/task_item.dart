import 'package:cloud_firestore/cloud_firestore.dart';

/// A task for today (collection "tasks").
class TaskItem {
  final String id;
  final String title;
  final DateTime dueAt;
  final bool done;

  const TaskItem({
    required this.id,
    required this.title,
    required this.dueAt,
    required this.done,
  });

  factory TaskItem.fromDoc(String id, Map<String, dynamic> m) => TaskItem(
        id: id,
        title: (m['title'] ?? '') as String,
        dueAt: (m['dueAt'] as Timestamp).toDate(),
        done: (m['done'] ?? false) as bool,
      );
}
