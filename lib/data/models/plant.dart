/// A group of plants of one variety (collection "plants").
class Plant {
  final String id;
  final String greenhouseId;
  final String crop; // tomato, cucumber, pepper...
  final String variety;
  final int count;
  final String place; // greenhouse or garden
  final String status; // growing or planned
  final int row;

  const Plant({
    required this.id,
    required this.greenhouseId,
    required this.crop,
    required this.variety,
    required this.count,
    required this.place,
    required this.status,
    required this.row,
  });

  factory Plant.fromDoc(String id, Map<String, dynamic> m) => Plant(
        id: id,
        greenhouseId: (m['greenhouseId'] ?? '') as String,
        crop: (m['crop'] ?? '') as String,
        variety: (m['variety'] ?? '') as String,
        count: ((m['count'] ?? 1) as num).toInt(),
        place: (m['place'] ?? 'greenhouse') as String,
        status: (m['status'] ?? 'growing') as String,
        row: ((m['row'] ?? 1) as num).toInt(),
      );

  bool get growing => status == 'growing';

  String get cropName {
    switch (crop) {
      case 'tomato':
        return 'tomato';
      case 'cucumber':
        return 'Cucumber';
      case 'pepper':
        return 'pepper';
      case 'eggplant':
        return 'Eggplant';
      case 'potato':
        return 'Potato';
      case 'carrot':
        return 'Carrot';
      default:
        return crop;
    }
  }

  /// Name shown in lists: "Bull's Heart tomato", "Cucumber "Competitor"".
  String get title {
    if (crop == 'tomato' || crop == 'pepper') {
      return crop == 'tomato' ? '$variety tomato' : 'The "$variety" pepper';
    }
    return '$cropName "$variety"';
  }

  String get emoji {
    switch (crop) {
      case 'tomato':
        return '🍅';
      case 'cucumber':
        return '🥒';
      case 'pepper':
        return '🌶️';
      case 'eggplant':
        return '🍆';
      case 'potato':
        return '🥔';
      case 'carrot':
        return '🥕';
      default:
        return '🌱';
    }
  }
}
