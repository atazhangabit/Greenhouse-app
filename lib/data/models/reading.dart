import 'package:cloud_firestore/cloud_firestore.dart';

/// One set of sensor values (collection "readings").
class Reading {
  final String greenhouseId;
  final DateTime timestamp;
  final double tempAir; // °C
  final double humidityAir; // %
  final double soilMoisture; // %
  final double soilTemp; // °C (soil temperature)
  final double light; // lux

  const Reading({
    required this.greenhouseId,
    required this.timestamp,
    required this.tempAir,
    required this.humidityAir,
    required this.soilMoisture,
    required this.soilTemp,
    required this.light,
  });

  factory Reading.fromMap(Map<String, dynamic> m) => Reading(
        greenhouseId: (m['greenhouseId'] ?? '') as String,
        timestamp: (m['timestamp'] as Timestamp).toDate(),
        tempAir: (m['tempAir'] as num).toDouble(),
        humidityAir: (m['humidityAir'] as num).toDouble(),
        soilMoisture: (m['soilMoisture'] as num).toDouble(),
        soilTemp: ((m['soilTemp'] ?? 20) as num).toDouble(),
        light: (m['light'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'greenhouseId': greenhouseId,
        'timestamp': Timestamp.fromDate(timestamp),
        'tempAir': tempAir,
        'humidityAir': humidityAir,
        'soilMoisture': soilMoisture,
        'soilTemp': soilTemp,
        'light': light,
      };
}
