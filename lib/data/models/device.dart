import 'package:cloud_firestore/cloud_firestore.dart';

/// A device that can be switched on or off (collection "devices").
class Device {
  final String id;
  final String greenhouseId;
  final String type; // drip_irrigation, supply_vent, exhaust_vent, lighting, thermobox
  final bool state; // true = on
  final DateTime lastChanged;

  const Device({
    required this.id,
    required this.greenhouseId,
    required this.type,
    required this.state,
    required this.lastChanged,
  });

  factory Device.fromDoc(String id, Map<String, dynamic> m) => Device(
        id: id,
        greenhouseId: (m['greenhouseId'] ?? '') as String,
        type: (m['type'] ?? '') as String,
        state: (m['state'] ?? false) as bool,
        lastChanged: (m['lastChanged'] as Timestamp).toDate(),
      );

  String get title {
    switch (type) {
      case 'drip_irrigation':
        return 'Watering (drip)';
      case 'supply_vent':
        return 'Supply ventilation';
      case 'exhaust_vent':
        return 'Exhaust ventilation';
      case 'lighting':
        return 'Lighting';
      case 'thermobox':
        return 'Thermobox (heater)';
      default:
        return type;
    }
  }

  bool get isVent => type == 'supply_vent' || type == 'exhaust_vent';

  /// "Turned on" / "Turned off" or "Open" / "Closed" for ventilation.
  String get stateText {
    if (isVent) return state ? 'Open' : 'Closed';
    return state ? 'Turned on' : 'Turned off';
  }

  /// Where the device gets its energy (shown on the Control screen).
  String get powerSource {
    switch (type) {
      case 'lighting':
        return 'wind generator';
      case 'thermobox':
        return 'solar battery';
      default:
        return '';
    }
  }
}
