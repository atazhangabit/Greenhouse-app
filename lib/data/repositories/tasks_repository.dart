import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/task_item.dart';

class TasksRepository {
  CollectionReference<Map<String, dynamic>> get _col => UserData.col('tasks');

  Stream<List<TaskItem>> watchAll() {
    return _col.snapshots().map((s) {
      final list = s.docs.map((d) => TaskItem.fromDoc(d.id, d.data())).toList();
      list.sort((a, b) => a.dueAt.compareTo(b.dueAt));
      return list;
    });
  }

  Future<void> setDone(String id, bool done) => _col.doc(id).update({'done': done});

  Future<void> add(String title) => _col.add({
        'greenhouseId': 'gh1',
        'title': title,
        'dueAt': Timestamp.fromDate(DateTime.now()),
        'plantId': '',
        'done': false,
      });
}
