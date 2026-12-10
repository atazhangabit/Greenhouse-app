import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/device.dart';

class DevicesRepository {
  CollectionReference<Map<String, dynamic>> get _col => UserData.col('devices');

  Stream<List<Device>> watchAll() {
    return _col.snapshots().map((s) {
      final list = s.docs.map((d) => Device.fromDoc(d.id, d.data())).toList();
      list.sort((a, b) => a.type.compareTo(b.type));
      return list;
    });
  }

  /// Writes the new state to the database (week 4 adds the confirmation).
  Future<void> setState(String id, bool on) {
    return _col.doc(id).update({
      'state': on,
      'lastChanged': Timestamp.now(),
    });
  }

  /// Writes the new state, then reads it back from the SERVER to confirm.
  /// Throws if the database does not answer within 5 seconds.
  /// Returns how long it took.
  Future<Duration> setStateConfirmed(String id, bool on) async {
    final sw = Stopwatch()..start();
    final ref = _col.doc(id);
    await ref
        .update({'state': on, 'lastChanged': Timestamp.now()})
        .timeout(const Duration(seconds: 5));
    final snap = await ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 5));
    if ((snap.data()?['state'] as bool?) != on) {
      throw StateError('The database did not save the new state');
    }
    return sw.elapsed;
  }
}
