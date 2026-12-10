import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/reading.dart';

/// All access to the "readings" collection lives here (data layer).
class ReadingsRepository {
  CollectionReference<Map<String, dynamic>> get _col => UserData.col('readings');

  /// Latest reading; updates by itself when the database changes.
  /// Week 3 has one greenhouse, so no filter by greenhouseId yet
  /// (week 4 adds it together with a composite index).
  Stream<Reading?> watchLatest() {
    return _col
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty ? null : Reading.fromMap(s.docs.first.data()));
  }

  /// All readings of the last [days] days, oldest first.
  Future<List<Reading>> history({int days = 7}) async {
    final from = Timestamp.fromDate(DateTime.now().subtract(Duration(days: days)));
    final s = await _col
        .where('timestamp', isGreaterThanOrEqualTo: from)
        .orderBy('timestamp')
        .get();
    return s.docs.map((d) => Reading.fromMap(d.data())).toList();
  }
}
