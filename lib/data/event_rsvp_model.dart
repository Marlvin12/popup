enum RSVPStatus {
  going,
  maybe,
  notGoing,
}

class EventRSVPModel {
  final String id;
  final String eventId;
  final String userId;
  final RSVPStatus status;
  final bool checkedIn;
  final DateTime? checkInTime;
  final DateTime createdAt;

  const EventRSVPModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.status,
    this.checkedIn = false,
    this.checkInTime,
    required this.createdAt,
  });

  factory EventRSVPModel.fromJson(Map<String, dynamic> json) {
    return EventRSVPModel(
      id: json['id'] ?? '',
      eventId: json['event_id'] ?? '',
      userId: json['user_id'] ?? '',
      status: RSVPStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RSVPStatus.going,
      ),
      checkedIn: json['checked_in'] ?? false,
      checkInTime: json['check_in_time'] != null 
          ? DateTime.parse(json['check_in_time']) 
          : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_id': eventId,
      'user_id': userId,
      'status': status.name,
      'checked_in': checkedIn,
      'check_in_time': checkInTime?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
