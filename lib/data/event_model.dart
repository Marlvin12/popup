enum EventCategory {
  party,
  food,
  sports,
  study,
  social,
  music,
  arts,
  academic,
  networking,
  other,
}

class EventModel {
  final String id;
  final String hostId;
  final String title;
  final String? description;
  final EventCategory category;
  final String locationName;
  final Map<String, double> coordinates;
  final String? campusZone;
  final DateTime startsAt;
  final DateTime endsAt;
  final int? durationMinutes;
  final int? maxCapacity;
  final int currentRsvps;
  final int viewCount;
  final double heatScore;
  final String? coverImageUrl;
  final Map<String, int> reactions;
  final bool isActive;
  final bool isFeatured;
  final bool isExclusive;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Legacy fields for backward compatibility
  final String? creatorName;
  final String? creatorAvatar;
  final String? imageHash;
  final List<String> tags;
  final String gradient;

  const EventModel({
    required this.id,
    required this.hostId,
    required this.title,
    this.description,
    required this.category,
    required this.locationName,
    required this.coordinates,
    this.campusZone,
    required this.startsAt,
    required this.endsAt,
    this.durationMinutes,
    this.maxCapacity,
    this.currentRsvps = 0,
    this.viewCount = 0,
    this.heatScore = 0.0,
    this.coverImageUrl,
    this.reactions = const {"fire": 0, "electric": 0, "legendary": 0},
    this.isActive = true,
    this.isFeatured = false,
    this.isExclusive = false,
    required this.createdAt,
    required this.updatedAt,
    // Legacy fields
    this.creatorName,
    this.creatorAvatar,
    this.imageHash,
    this.tags = const [],
    this.gradient = 'linear-gradient(135deg, #4C6FFF, #8B5CF6)',
  });

  // Legacy getters for backward compatibility
  DateTime get startTime => startsAt;
  DateTime get endTime => endsAt;
  String get location => locationName;
  int get rsvpCount => currentRsvps;
  int get maxSpots => maxCapacity ?? 0;
  String get imageUrl => coverImageUrl ?? '';
  bool get isLive => isActive && startsAt.isBefore(DateTime.now()) && endsAt.isAfter(DateTime.now());
  double get latitude => coordinates['lat'] ?? 0.0;
  double get longitude => coordinates['lng'] ?? 0.0;

  // Calculate countdown in minutes
  int get countdownMinutes {
    final now = DateTime.now();
    if (startsAt.isBefore(now)) return 0;
    return startsAt.difference(now).inMinutes;
  }

  // Format countdown as MM:SS
  String get countdownFormatted {
    final minutes = countdownMinutes;
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${remainingMinutes}m';
    } else {
      return '${remainingMinutes}m';
    }
  }

  // Check if event has spots available
  bool get hasAvailableSpots {
    if (maxCapacity == null) return true; // Unlimited spots
    return currentRsvps < maxCapacity!;
  }

  // Get total reactions count
  int get totalReactions {
    return reactions.values.fold(0, (sum, count) => sum + count);
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    Map<String, double> coordinates = {};
    if (json['coordinates'] != null) {
      if (json['coordinates'] is Map) {
        final coords = json['coordinates'] as Map<String, dynamic>;
        coordinates = coords.map((k, v) => MapEntry(k, (v as num).toDouble()));
      }
    } else {
      // Fallback to legacy latitude/longitude fields
      coordinates = {
        'lat': (json['latitude'] ?? 0.0).toDouble(),
        'lng': (json['longitude'] ?? 0.0).toDouble(),
      };
    }

    Map<String, int> reactions = {"fire": 0, "electric": 0, "legendary": 0};
    if (json['reactions'] != null) {
      if (json['reactions'] is Map) {
        final reactionData = json['reactions'] as Map<String, dynamic>;
        reactions = reactionData.map((k, v) => MapEntry(k, (v as num).toInt()));
      }
    }

    return EventModel(
      id: json['id'] ?? '',
      hostId: json['host_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      category: EventCategory.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['category']?.toString().toLowerCase() ?? 'other'),
        orElse: () => EventCategory.other,
      ),
      locationName: json['location_name'] ?? json['location'] ?? '',
      coordinates: coordinates,
      campusZone: json['campus_zone'],
      startsAt: DateTime.parse(json['starts_at'] ?? json['startTime'] ?? DateTime.now().toIso8601String()),
      endsAt: DateTime.parse(json['ends_at'] ?? json['endTime'] ?? DateTime.now().add(const Duration(hours: 2)).toIso8601String()),
      durationMinutes: json['duration_minutes']?.toInt(),
      maxCapacity: json['max_capacity']?.toInt() ?? json['maxSpots']?.toInt(),
      currentRsvps: json['current_rsvps'] ?? json['rsvpCount'] ?? 0,
      viewCount: json['view_count'] ?? 0,
      heatScore: (json['heat_score'] ?? 0.0).toDouble(),
      coverImageUrl: json['cover_image_url'] ?? json['imageUrl'],
      reactions: reactions,
      isActive: json['is_active'] ?? true,
      isFeatured: json['is_featured'] ?? false,
      isExclusive: json['is_exclusive'] ?? false,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
      // Legacy fields
      creatorName: json['creatorName'],
      creatorAvatar: json['creatorAvatar'],
      imageHash: json['imageHash'],
      tags: List<String>.from(json["tags"]?.map((x) => x) ?? []),
      gradient: json['gradient'] ?? 'linear-gradient(135deg, #4C6FFF, #8B5CF6)',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'host_id': hostId,
    'title': title,
    'description': description,
    'category': category.name,
    'location_name': locationName,
    'coordinates': coordinates,
    'campus_zone': campusZone,
    'starts_at': startsAt.toIso8601String(),
    'ends_at': endsAt.toIso8601String(),
    'duration_minutes': durationMinutes,
    'max_capacity': maxCapacity,
    'current_rsvps': currentRsvps,
    'view_count': viewCount,
    'heat_score': heatScore,
    'cover_image_url': coverImageUrl,
    'reactions': reactions,
    'is_active': isActive,
    'is_featured': isFeatured,
    'is_exclusive': isExclusive,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    // Legacy fields for backward compatibility
    'creatorName': creatorName,
    'creatorAvatar': creatorAvatar,
    'imageHash': imageHash,
    'tags': tags,
    'gradient': gradient,
    'location': locationName,
    'startTime': startsAt.toIso8601String(),
    'endTime': endsAt.toIso8601String(),
    'rsvpCount': currentRsvps,
    'maxSpots': maxCapacity,
    'imageUrl': coverImageUrl,
    'latitude': latitude,
    'longitude': longitude,
    'isLive': isLive,
  };
}
