class DisasterHistoryItem {
  final String id;
  final String type;
  final String title;
  final String location;
  final DateTime occurredAt;
  final String description;
  final double? magnitude;
  final double? depth;
  final String? warningLevel;
  final String source;
  final DateTime receivedAt;

  const DisasterHistoryItem({
    required this.id,
    required this.type,
    required this.title,
    required this.location,
    required this.occurredAt,
    required this.description,
    this.magnitude,
    this.depth,
    this.warningLevel,
    required this.source,
    required this.receivedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'location': location,
        'occurredAt': occurredAt.toIso8601String(),
        'description': description,
        'magnitude': magnitude,
        'depth': depth,
        'warningLevel': warningLevel,
        'source': source,
        'receivedAt': receivedAt.toIso8601String(),
      };

  factory DisasterHistoryItem.fromJson(Map<String, dynamic> json) =>
      DisasterHistoryItem(
        id: json['id'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        location: json['location'] as String,
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        description: json['description'] as String? ?? '',
        magnitude: (json['magnitude'] as num?)?.toDouble(),
        depth: (json['depth'] as num?)?.toDouble(),
        warningLevel: json['warningLevel'] as String?,
        source: json['source'] as String? ?? '',
        receivedAt: DateTime.parse(json['receivedAt'] as String),
      );
}
