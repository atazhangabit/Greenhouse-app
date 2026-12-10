import 'package:cloud_firestore/cloud_firestore.dart';

/// A notification (collection "alerts").
class AlertItem {
  final String id;
  final String type; // overheat, dry_soil, soil_hot, offline, done
  final String title;
  final String message;
  final DateTime timestamp;
  final bool read;

  const AlertItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.read,
  });

  factory AlertItem.fromDoc(String id, Map<String, dynamic> m) => AlertItem(
        id: id,
        type: (m['type'] ?? '') as String,
        title: (m['title'] ?? '') as String,
        message: (m['message'] ?? '') as String,
        timestamp: (m['timestamp'] as Timestamp).toDate(),
        read: (m['read'] ?? false) as bool,
      );
}
