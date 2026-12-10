import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/plant.dart';

class PlantsRepository {
  CollectionReference<Map<String, dynamic>> get _col => UserData.col('plants');

  Stream<List<Plant>> watchAll() {
    return _col.snapshots().map((s) {
      final list = s.docs.map((d) => Plant.fromDoc(d.id, d.data())).toList();
      list.sort((a, b) => a.row.compareTo(b.row));
      return list;
    });
  }

  Future<void> add({
    required String crop,
    required String variety,
    required int count,
    required String place,
    required String status,
  }) {
    return _col.add({
      'greenhouseId': 'gh1',
      'crop': crop,
      'variety': variety,
      'count': count,
      'place': place,
      'status': status,
      'row': 9,
      'plantedAt': Timestamp.now(),
    });
  }
}
