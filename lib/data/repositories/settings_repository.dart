import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  DocumentReference<Map<String, dynamic>> get _doc => UserData.col('settings').doc('main');

  Stream<AppSettings> watch() {
    return _doc.snapshots().map((s) {
      final data = s.data();
      return data == null ? AppSettings.defaults : AppSettings.fromMap(data);
    });
  }
}
