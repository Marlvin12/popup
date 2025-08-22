enum ReactionType {
  fire,
  electric,
  legendary,
}

class EventReactionModel {
  final String id;
  final String eventId;
  final String userId;
  final ReactionType reactionType;
  final DateTime createdAt;

  const EventReactionModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.reactionType,
    required this.createdAt,
  });

  factory EventReactionModel.fromJson(Map<String, dynamic> json) {
    return EventReactionModel(
      id: json['id'] ?? '',
      eventId: json['event_id'] ?? '',
      userId: json['user_id'] ?? '',
      reactionType: ReactionType.values.firstWhere(
        (e) => e.name == json['reaction_type'],
        orElse: () => ReactionType.fire,
      ),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_id': eventId,
      'user_id': userId,
      'reaction_type': reactionType.name,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
