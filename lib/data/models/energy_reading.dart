import 'package:cloud_firestore/cloud_firestore.dart';

/// Energy of the greenhouse (collection "energy"):
/// wind generator -> lighting, solar battery -> thermobox heater.
class EnergyReading {
  final DateTime timestamp;
  final double windPowerW; // wind generator, watts
  final double solarPowerW; // solar panel, watts
  final double batteryPercent; // battery charge, %

  const EnergyReading({
    required this.timestamp,
    required this.windPowerW,
    required this.solarPowerW,
    required this.batteryPercent,
  });

  factory EnergyReading.fromMap(Map<String, dynamic> m) => EnergyReading(
        timestamp: (m['timestamp'] as Timestamp).toDate(),
        windPowerW: ((m['windPowerW'] ?? 0) as num).toDouble(),
        solarPowerW: ((m['solarPowerW'] ?? 0) as num).toDouble(),
        batteryPercent: ((m['batteryPercent'] ?? 0) as num).toDouble(),
      );
}
