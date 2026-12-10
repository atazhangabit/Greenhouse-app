import 'package:cloud_firestore/cloud_firestore.dart';

/// One journal record about a plant (collection "journal").
class JournalEntry {
  final String id;
  final String plantId;
  final String plantTitle;
  final String crop;
  final String title;
  final String type; // watering, feeding, pruning, disease, harvest
  final String note;
  final DateTime timestamp;

  const JournalEntry({
    required this.id,
    required this.plantId,
    required this.plantTitle,
    required this.crop,
    required this.title,
    required this.type,
    required this.note,
    required this.timestamp,
  });

  factory JournalEntry.fromDoc(String id, Map<String, dynamic> m) =>
      JournalEntry(
        id: id,
        plantId: (m['plantId'] ?? '') as String,
        plantTitle: (m['plantTitle'] ?? '') as String,
        crop: (m['crop'] ?? '') as String,
        title: (m['title'] ?? '') as String,
        type: (m['type'] ?? '') as String,
        note: (m['note'] ?? '') as String,
        timestamp: (m['timestamp'] as Timestamp).toDate(),
      );

  String get typeName {
    switch (type) {
      case 'watering':
        return 'Watering';
      case 'feeding':
        return 'Fertilizers';
      case 'pruning':
        return 'Cutting';
      case 'disease':
        return 'Spots on the leaves';
      case 'harvest':
        return 'Harvest';
      default:
        return type;
    }
  }

  String get heading => title.isEmpty ? typeName : title;
}
