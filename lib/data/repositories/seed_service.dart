import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../user_data.dart';

/// Fills the CURRENT USER's branch of the database with test data
/// (called from Settings > "Load test data").
/// It is part of the app, so no extra programs are needed.
/// Creates: 7.5 days of hourly readings (with out-of-range values for week 5),
/// 5 devices, settings, alerts, plants, journal entries and tasks.
class SeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const _collections = [
    'readings', 'energy', 'devices', 'settings', 'alerts', 'plants', 'journal', 'tasks'
  ];

  Future<void> run() async {
    for (final name in _collections) {
      await _clear(name);
    }
    final now = DateTime.now();
    final batch = _db.batch();

    // --- readings: 180 hourly values (7.5 days) + the current one ---
    final rnd = Random(42);
    for (int i = 180; i >= 1; i--) {
      final t = now.subtract(Duration(hours: i));
      final dayPart = sin((t.hour - 8) / 24 * 2 * pi);
      double temp = 22 + 7 * dayPart + rnd.nextDouble() * 1.6 - 0.8;
      double hum = 62 - 14 * dayPart + rnd.nextDouble() * 4 - 2;
      final hoursSinceWatering = (t.hour - 18 + 24) % 24;
      double soil = 52 - hoursSinceWatering * 0.9 + rnd.nextDouble() * 1.2;
      double soilTemp = 19 + 5 * sin((t.hour - 11) / 24 * 2 * pi) + rnd.nextDouble() * 0.8 - 0.4;
      double light = (t.hour >= 6 && t.hour <= 20)
          ? max(0.0, 9000 * sin((t.hour - 6) / 14 * pi))
          : 0.0;
      // out-of-range values, used to test alerts in week 5
      if (i == 100) temp = 45.2; // heat
      if (i == 60) soil = 14.0; // very dry soil
      if (i == 30) hum = 97.0; // too humid
      if (i == 150) temp = 6.5; // too cold
      if (i == 80) soilTemp = 36.4; // soil above 35: drip irrigation 2-3 min
      batch.set(UserData.col('readings').doc(), {
        'greenhouseId': 'gh1',
        'timestamp': Timestamp.fromDate(t),
        'tempAir': double.parse(temp.toStringAsFixed(1)),
        'humidityAir': double.parse(hum.toStringAsFixed(1)),
        'soilMoisture': double.parse(soil.toStringAsFixed(1)),
        'soilTemp': double.parse(soilTemp.toStringAsFixed(1)),
        'light': light.roundToDouble(),
      });
    }
    // current reading (normal values)
    batch.set(UserData.col('readings').doc(), {
      'greenhouseId': 'gh1',
      'timestamp': Timestamp.fromDate(now),
      'tempAir': 27.5,
      'humidityAir': 62.0,
      'soilMoisture': 41.0,
      'soilTemp': 22.0,
      'light': 8400.0,
    });

    // --- energy: wind generator, solar panel, battery (24 hourly values) ---
    for (int i = 24; i >= 1; i--) {
      final t = now.subtract(Duration(hours: i));
      final sun = (t.hour >= 7 && t.hour <= 19)
          ? max(0.0, 300 * sin((t.hour - 7) / 12 * pi))
          : 0.0;
      batch.set(UserData.col('energy').doc(), {
        'greenhouseId': 'gh1',
        'timestamp': Timestamp.fromDate(t),
        'windPowerW': (40 + rnd.nextDouble() * 120).roundToDouble(),
        'solarPowerW': sun.roundToDouble(),
        'batteryPercent': (55 + 25 * sin((t.hour - 6) / 24 * 2 * pi)).roundToDouble(),
      });
    }
    batch.set(UserData.col('energy').doc(), {
      'greenhouseId': 'gh1',
      'timestamp': Timestamp.fromDate(now),
      'windPowerW': 95.0,
      'solarPowerW': 210.0,
      'batteryPercent': 72.0,
    });

    // --- devices: drip irrigation, 2 kinds of ventilation, lighting (wind), thermobox (solar) ---
    for (final d in [
      ['drip_irrigation', false],
      ['supply_vent', false],
      ['exhaust_vent', false],
      ['lighting', true],
      ['thermobox', false],
    ]) {
      batch.set(UserData.col('devices').doc(d[0] as String), {
        'greenhouseId': 'gh1',
        'type': d[0],
        'state': d[1],
        'lastChanged': Timestamp.fromDate(now.subtract(const Duration(hours: 3))),
      });
    }

    // --- settings ---
    batch.set(UserData.col('settings').doc('main'), {
      'greenhouseId': 'gh1',
      'thresholds': {
        'tempMax': 35,
        'tempMin': 10,
        'soilMin': 30,
        'humidityMax': 85,
        'soilTempMax': 35,
        'thermoTarget': 18,
      },
      'schedule': {
        'irrigationTime': '07:00',
        'irrigationMinutes': 2,
        'dripMinMinutes': 2,
        'dripMaxMinutes': 3,
      },
      'units': 'C',
      'language': 'en',
      'helper': true,
    });

    // --- alerts: [type, title, message, hours ago] ---
    final alerts = [
      ['overheat', 'Overheating after ~2 hours',
        'After ~2 hours, the temperature will exceed 35 °C', 0],
      ['dry_soil', 'Dry soil',
        'Humidity is 24%, below the threshold of 30%', 27],
      ['done', 'Watering is completed', 'Automatic watering, 2 minutes', 28],
      ['soil_hot', 'Hot soil',
        'Soil temperature 36.4 °C is above 35 °C: drip irrigation 2–3 min', 80],
      ['offline', 'There is no connection to the greenhouse',
        'This is what a connection loss looks like: the application shows the last known values and the time they were received.', 40],
    ];
    for (final a in alerts) {
      batch.set(UserData.col('alerts').doc(), {
        'greenhouseId': 'gh1',
        'type': a[0],
        'title': a[1],
        'message': a[2],
        'timestamp': Timestamp.fromDate(now.subtract(Duration(hours: a[3] as int))),
        'read': false,
      });
    }

    // --- plants: greenhouse 12 growing + 3 planned, garden bed 54 growing (66 in total) ---
    final plants = [
      ['tomato', "Bull's Heart", 5, 'greenhouse', 'growing', 1],
      ['cucumber', 'Competitor', 4, 'greenhouse', 'growing', 2],
      ['pepper', 'California Miracle', 3, 'greenhouse', 'growing', 3],
      ['pepper', 'Bogatyr', 3, 'greenhouse', 'planned', 3],
      ['potato', 'Red Scarlett', 40, 'garden', 'growing', 4],
      ['carrot', 'Nantes', 14, 'garden', 'growing', 5],
    ];
    final plantIds = <String>[];
    for (final p in plants) {
      final ref = UserData.col('plants').doc();
      plantIds.add(ref.id);
      batch.set(ref, {
        'greenhouseId': 'gh1',
        'crop': p[0],
        'variety': p[1],
        'count': p[2],
        'place': p[3],
        'status': p[4],
        'row': p[5],
        'plantedAt': Timestamp.fromDate(now.subtract(const Duration(days: 30))),
      });
    }

    // --- journal: [type, title, note, plant index, crop, day offset, hour, minute] ---
    final journal = [
      ['watering', 'Watering tomatoes', '2 min, automatically', 0, 'tomato', 0, 7, 0],
      ['feeding', 'Fertilizers cucumbers', 'Ash infusion', 1, 'cucumber', 0, 9, 30],
      ['pruning', 'Cutting', 'Removed side shoots', 0, 'tomato', 0, 11, 15],
      ['disease', 'Spots on the leaves', 'Took a picture, the AI asked', 2, 'pepper', 1, 19, 40],
      ['harvest', 'Harvest', 'Collected 12 pieces', 0, 'tomato', 1, 8, 20],
    ];
    for (final j in journal) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: j[5] as int));
      batch.set(UserData.col('journal').doc(), {
        'greenhouseId': 'gh1',
        'plantId': plantIds[j[3] as int],
        'plantTitle': j[1],
        'crop': j[4],
        'title': j[1],
        'type': j[0],
        'note': j[2],
        'photoUrl': '',
        'timestamp': Timestamp.fromDate(
            DateTime(day.year, day.month, day.day, j[6] as int, j[7] as int)),
      });
    }

    // --- tasks for today (3 of 5 done = 60%) ---
    final tasks = [
      ['Watering tomatoes', 8, true],
      ['Open window', 10, true],
      ['Watering cucumbers', 12, true],
      ['Add fertilizers', 18, false],
      ['Check for insects', 19, false],
    ];
    for (final t in tasks) {
      batch.set(UserData.col('tasks').doc(), {
        'greenhouseId': 'gh1',
        'title': t[0],
        'dueAt': Timestamp.fromDate(DateTime(now.year, now.month, now.day, t[1] as int)),
        'plantId': '',
        'done': t[2],
      });
    }

    await batch.commit();
  }

  /// Called when a new user registers: 5 devices (all off) and default settings,
  /// so that the Control screen works. Readings come from the greenhouse (or test data).
  Future<void> createDefaults() async {
    final now = DateTime.now();
    final batch = _db.batch();
    for (final type in ['drip_irrigation', 'supply_vent', 'exhaust_vent', 'lighting', 'thermobox']) {
      batch.set(UserData.col('devices').doc(type), {
        'greenhouseId': 'gh1',
        'type': type,
        'state': false,
        'lastChanged': Timestamp.fromDate(now),
      });
    }
    batch.set(UserData.col('settings').doc('main'), {
      'greenhouseId': 'gh1',
      'thresholds': {
        'tempMax': 35,
        'tempMin': 10,
        'soilMin': 30,
        'humidityMax': 85,
        'soilTempMax': 35,
        'thermoTarget': 18,
      },
      'schedule': {
        'irrigationTime': '07:00',
        'irrigationMinutes': 2,
        'dripMinMinutes': 2,
        'dripMaxMinutes': 3,
      },
      'units': 'C',
      'language': 'en',
      'helper': true,
    });
    await batch.commit();
  }

  /// Adds one new reading "now" (for the demo: the Main screen updates by itself).
  Future<void> addReading() {
    final rnd = Random();
    return UserData.col('readings').add({
      'greenhouseId': 'gh1',
      'timestamp': Timestamp.now(),
      'tempAir': double.parse((24 + rnd.nextDouble() * 8).toStringAsFixed(1)),
      'humidityAir': double.parse((55 + rnd.nextDouble() * 15).toStringAsFixed(1)),
      'soilMoisture': double.parse((35 + rnd.nextDouble() * 15).toStringAsFixed(1)),
      'soilTemp': double.parse((19 + rnd.nextDouble() * 5).toStringAsFixed(1)),
      'light': (6000 + rnd.nextInt(3500)).toDouble(),
    });
  }

  Future<void> _clear(String name) async {
    final snap = await UserData.col(name).get();
    if (snap.docs.isEmpty) return;
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }
}
