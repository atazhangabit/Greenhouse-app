import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/journal_entry.dart';

class JournalRepository {
  CollectionReference<Map<String, dynamic>> get _col => UserData.col('journal');

  Stream<List<JournalEntry>> watchAll() {
    return _col
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map((d) => JournalEntry.fromDoc(d.id, d.data())).toList());
  }

  Future<void> add({
    required String plantId,
    required String plantTitle,
    required String crop,
    required String title,
    required String type,
    required String note,
  }) {
    return _col.add({
      'greenhouseId': 'gh1',
      'plantId': plantId,
      'plantTitle': plantTitle,
      'crop': crop,
      'title': title,
      'type': type,
      'note': note,
      'photoUrl': '',
      'timestamp': Timestamp.now(),
    });
  }
}
