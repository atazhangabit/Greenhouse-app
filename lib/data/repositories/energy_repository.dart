import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/energy_reading.dart';

class EnergyRepository {
  CollectionReference<Map<String, dynamic>> get _col => UserData.col('energy');

  Stream<EnergyReading?> watchLatest() {
    return _col
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty ? null : EnergyReading.fromMap(s.docs.first.data()));
  }
}
