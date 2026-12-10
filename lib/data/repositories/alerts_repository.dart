import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/alert_item.dart';

class AlertsRepository {
  CollectionReference<Map<String, dynamic>> get _col => UserData.col('alerts');

  Stream<List<AlertItem>> watchAll() {
    return _col
        .orderBy('timestamp', descending: true)
        .limit(30)
        .snapshots()
        .map((s) => s.docs.map((d) => AlertItem.fromDoc(d.id, d.data())).toList());
  }
}
