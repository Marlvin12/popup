import 'dart:typed_data';
import 'package:popup_app/app/services/supabase_service.dart';
import 'package:popup_app/data/user_model.dart';
import 'package:popup_app/data/event_model.dart';

class UserService {
  static const String _usersTableName = 'users';

  // Get user by ID
  static Future<UserModel?> getUserById(String userId) async {
    try {
      final response = await SupabaseService.client
          .from(_usersTableName)
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) return null;
      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }

  // Get users by university domain
  static Future<List<UserModel>> getUsersByUniversity(String universityDomain) async {
    try {
      final response = await SupabaseService.client
          .from(_usersTableName)
          .select()
          .eq('university_domain', universityDomain)
          .eq('account_status', 'active')
          .order('created_at', ascending: false);

      return (response as List)
          .map((user) => UserModel.fromJson(user))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch users by university: $e');
    }
  }

  // Search users by name or username
  static Future<List<UserModel>> searchUsers(String query) async {
    try {
      final response = await SupabaseService.client
          .from(_usersTableName)
          .select()
          .eq('account_status', 'active')
          .or('display_name.ilike.%$query%,username.ilike.%$query%,first_name.ilike.%$query%,last_name.ilike.%$query%')
          .order('display_name', ascending: true)
          .limit(50);

      return (response as List)
          .map((user) => UserModel.fromJson(user))
          .toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  // Get events created by user
  static Future<List<EventModel>> getUserEvents(String userId) async {
    try {
      final response = await SupabaseService.client
          .from('events')
          .select()
          .eq('host_id', userId)
          .eq('is_active', true)
          .order('starts_at', ascending: false);

      return (response as List)
          .map((event) => EventModel.fromJson(event))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch user events: $e');
    }
  }

  // Get events user has RSVPed to
  static Future<List<EventModel>> getUserRSVPedEvents(String userId) async {
    try {
      final response = await SupabaseService.client
          .from('event_rsvps')
          .select('events!inner(*)')
          .eq('user_id', userId)
          .eq('status', 'going')
          .eq('events.is_active', true)
          .order('events.starts_at', ascending: true);

      return (response as List)
          .map((rsvp) => EventModel.fromJson(rsvp['events']))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch user RSVPed events: $e');
    }
  }

  // Update user stats (buzz score, streak, etc.)
  static Future<void> updateUserStats(String userId, {
    int? buzzScoreIncrease,
    bool? incrementStreak,
    bool? incrementEventsAttended,
    bool? incrementEventsCreated,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
        'last_activity': DateTime.now().toIso8601String(),
      };

      if (buzzScoreIncrease != null) {
        updates['buzz_score'] = 'buzz_score + $buzzScoreIncrease';
      }

      if (incrementStreak == true) {
        updates['streak_count'] = 'streak_count + 1';
      }

      if (incrementEventsAttended == true) {
        updates['total_events_attended'] = 'total_events_attended + 1';
      }

      if (incrementEventsCreated == true) {
        updates['events_created'] = 'events_created + 1';
      }

      await SupabaseService.client
          .from(_usersTableName)
          .update(updates)
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update user stats: $e');
    }
  }

  // Check if username is available
  static Future<bool> isUsernameAvailable(String username) async {
    try {
      final response = await SupabaseService.client
          .from(_usersTableName)
          .select('id')
          .eq('username', username)
          .maybeSingle();

      return response == null;
    } catch (e) {
      throw Exception('Failed to check username availability: $e');
    }
  }

  // Update user avatar
  static Future<String> uploadAvatar(String userId, Uint8List fileBytes, String fileName) async {
    try {
      final avatarFileName = 'avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}_$fileName';
      
      await SupabaseService.client.storage
          .from('avatars')
          .uploadBinary(avatarFileName, fileBytes);

      final publicUrl = SupabaseService.client.storage
          .from('avatars')
          .getPublicUrl(avatarFileName);

      // Update user's avatar URL in the database
      await SupabaseService.client
          .from(_usersTableName)
          .update({
            'avatar_url': publicUrl,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload avatar: $e');
    }
  }

  // Get user activity summary
  static Future<Map<String, dynamic>> getUserActivitySummary(String userId) async {
    try {
      // Get user's basic info
      final user = await getUserById(userId);
      if (user == null) {
        throw Exception('User not found');
      }

      // Get events created
      final eventsCreated = await getUserEvents(userId);
      
      // Get events RSVPed to
      final eventsRSVPed = await getUserRSVPedEvents(userId);

      // Get recent activities (you might want to create a user_activities table for this)
      // For now, we'll just return basic stats

      return {
        'user': user.toJson(),
        'events_created_count': eventsCreated.length,
        'events_rsvped_count': eventsRSVPed.length,
        'buzz_score': user.buzzScore,
        'streak_count': user.streakCount,
        'total_events_attended': user.totalEventsAttended,
        'recent_events_created': eventsCreated.take(5).map((e) => e.toJson()).toList(),
        'upcoming_events_rsvped': eventsRSVPed.take(5).map((e) => e.toJson()).toList(),
      };
    } catch (e) {
      throw Exception('Failed to get user activity summary: $e');
    }
  }

  // Update user notification preferences
  static Future<void> updateNotificationPreferences(
    String userId,
    Map<String, dynamic> preferences,
  ) async {
    try {
      await SupabaseService.client
          .from(_usersTableName)
          .update({
            'notification_preferences': preferences,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update notification preferences: $e');
    }
  }
}
