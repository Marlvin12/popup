enum YearInSchool {
  freshman,
  sophomore,
  junior,
  senior,
  graduate,
}

enum AccountStatus {
  active,
  inactive,
  suspended,
  pending,
}

class UserModel {
  final String id;
  final String email;
  final String? username;
  final String? displayName;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String universityDomain;
  final String? universityName;
  final String? major;
  final YearInSchool? yearInSchool;
  final bool campusVerified;
  final AccountStatus accountStatus;
  final int buzzScore;
  final int streakCount;
  final int totalEventsAttended;
  final int eventsCreated;
  final DateTime? lastActivity;
  final DateTime? lastLogin;
  final String profileVisibility;
  final bool locationSharing;
  final Map<String, dynamic>? notificationPreferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    this.username,
    this.displayName,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    required this.universityDomain,
    this.universityName,
    this.major,
    this.yearInSchool,
    this.campusVerified = false,
    this.accountStatus = AccountStatus.active,
    this.buzzScore = 0,
    this.streakCount = 0,
    this.totalEventsAttended = 0,
    this.eventsCreated = 0,
    this.lastActivity,
    this.lastLogin,
    this.profileVisibility = 'campus',
    this.locationSharing = true,
    this.notificationPreferences,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      username: json['username'],
      displayName: json['display_name'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      avatarUrl: json['avatar_url'],
      universityDomain: json['university_domain'] ?? '',
      universityName: json['university_name'],
      major: json['major'],
      yearInSchool: json['year_in_school'] != null 
          ? YearInSchool.values.firstWhere(
              (e) => e.name == json['year_in_school'],
              orElse: () => YearInSchool.freshman,
            )
          : null,
      campusVerified: json['campus_verified'] ?? false,
      accountStatus: AccountStatus.values.firstWhere(
        (e) => e.name == json['account_status'],
        orElse: () => AccountStatus.active,
      ),
      buzzScore: json['buzz_score'] ?? 0,
      streakCount: json['streak_count'] ?? 0,
      totalEventsAttended: json['total_events_attended'] ?? 0,
      eventsCreated: json['events_created'] ?? 0,
      lastActivity: json['last_activity'] != null 
          ? DateTime.parse(json['last_activity']) 
          : null,
      lastLogin: json['last_login'] != null 
          ? DateTime.parse(json['last_login']) 
          : null,
      profileVisibility: json['profile_visibility'] ?? 'campus',
      locationSharing: json['location_sharing'] ?? true,
      notificationPreferences: json['notification_preferences'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'display_name': displayName,
      'first_name': firstName,
      'last_name': lastName,
      'avatar_url': avatarUrl,
      'university_domain': universityDomain,
      'university_name': universityName,
      'major': major,
      'year_in_school': yearInSchool?.name,
      'campus_verified': campusVerified,
      'account_status': accountStatus.name,
      'buzz_score': buzzScore,
      'streak_count': streakCount,
      'total_events_attended': totalEventsAttended,
      'events_created': eventsCreated,
      'last_activity': lastActivity?.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
      'profile_visibility': profileVisibility,
      'location_sharing': locationSharing,
      'notification_preferences': notificationPreferences,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return displayName ?? username ?? 'Anonymous';
  }
}
