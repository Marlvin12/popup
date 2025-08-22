import 'package:popup_app/app/services/supabase_service.dart';
import 'package:popup_app/app/services/event_service.dart';
import 'package:popup_app/data/event_rsvp_model.dart';
import 'package:popup_app/data/event_reaction_model.dart';

class RSVPService {
  static const String _rsvpTableName = 'event_rsvps';
  static const String _reactionTableName = 'event_reactions';

  // RSVP to an event
  static Future<EventRSVPModel> rsvpToEvent(String eventId, RSVPStatus status) async {
    try {
      final userId = SupabaseService.getCurrentUserId();
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Check if user already has an RSVP for this event
      final existingRsvp = await getUserRSVPForEvent(eventId, userId);
      
      if (existingRsvp != null) {
        // Update existing RSVP
        return await updateRSVP(existingRsvp.id, status);
      } else {
        // Create new RSVP
        final rsvpData = {
          'event_id': eventId,
          'user_id': userId,
          'status': status.name,
          'checked_in': false,
        };

        final response = await SupabaseService.client
            .from(_rsvpTableName)
            .insert(rsvpData)
            .select()
            .single();

        // Update event RSVP count
        await _updateEventRSVPCount(eventId);

        return EventRSVPModel.fromJson(response);
      }
    } catch (e) {
      throw Exception('Failed to RSVP to event: $e');
    }
  }

  // Update existing RSVP
  static Future<EventRSVPModel> updateRSVP(String rsvpId, RSVPStatus status) async {
    try {
      final response = await SupabaseService.client
          .from(_rsvpTableName)
          .update({'status': status.name})
          .eq('id', rsvpId)
          .select()
          .single();

      final rsvp = EventRSVPModel.fromJson(response);
      await _updateEventRSVPCount(rsvp.eventId);

      return rsvp;
    } catch (e) {
      throw Exception('Failed to update RSVP: $e');
    }
  }

  // Cancel RSVP
  static Future<void> cancelRSVP(String eventId) async {
    try {
      final userId = SupabaseService.getCurrentUserId();
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await SupabaseService.client
          .from(_rsvpTableName)
          .delete()
          .eq('event_id', eventId)
          .eq('user_id', userId);

      await _updateEventRSVPCount(eventId);
    } catch (e) {
      throw Exception('Failed to cancel RSVP: $e');
    }
  }

  // Get user's RSVP for a specific event
  static Future<EventRSVPModel?> getUserRSVPForEvent(String eventId, String userId) async {
    try {
      final response = await SupabaseService.client
          .from(_rsvpTableName)
          .select()
          .eq('event_id', eventId)
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) return null;
      return EventRSVPModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get user RSVP: $e');
    }
  }

  // Get all RSVPs for an event
  static Future<List<EventRSVPModel>> getEventRSVPs(String eventId) async {
    try {
      final response = await SupabaseService.client
          .from(_rsvpTableName)
          .select()
          .eq('event_id', eventId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((rsvp) => EventRSVPModel.fromJson(rsvp))
          .toList();
    } catch (e) {
      throw Exception('Failed to get event RSVPs: $e');
    }
  }

  // Check in to an event
  static Future<EventRSVPModel> checkInToEvent(String eventId) async {
    try {
      final userId = SupabaseService.getCurrentUserId();
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await SupabaseService.client
          .from(_rsvpTableName)
          .update({
            'checked_in': true,
            'check_in_time': DateTime.now().toIso8601String(),
          })
          .eq('event_id', eventId)
          .eq('user_id', userId)
          .select()
          .single();

      return EventRSVPModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to check in to event: $e');
    }
  }

  // Add reaction to an event
  static Future<EventReactionModel> addReaction(String eventId, ReactionType reactionType) async {
    try {
      final userId = SupabaseService.getCurrentUserId();
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Check if user already reacted to this event
      final existingReaction = await getUserReactionForEvent(eventId, userId);
      if (existingReaction != null) {
        // Update existing reaction
        return await updateReaction(existingReaction.id, reactionType);
      }

      // Create new reaction
      final reactionData = {
        'event_id': eventId,
        'user_id': userId,
        'reaction_type': reactionType.name,
      };

      final response = await SupabaseService.client
          .from(_reactionTableName)
          .insert(reactionData)
          .select()
          .single();

      await _updateEventReactionCounts(eventId);

      return EventReactionModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add reaction: $e');
    }
  }

  // Update existing reaction
  static Future<EventReactionModel> updateReaction(String reactionId, ReactionType reactionType) async {
    try {
      final response = await SupabaseService.client
          .from(_reactionTableName)
          .update({'reaction_type': reactionType.name})
          .eq('id', reactionId)
          .select()
          .single();

      final reaction = EventReactionModel.fromJson(response);
      await _updateEventReactionCounts(reaction.eventId);

      return reaction;
    } catch (e) {
      throw Exception('Failed to update reaction: $e');
    }
  }

  // Remove reaction from an event
  static Future<void> removeReaction(String eventId) async {
    try {
      final userId = SupabaseService.getCurrentUserId();
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await SupabaseService.client
          .from(_reactionTableName)
          .delete()
          .eq('event_id', eventId)
          .eq('user_id', userId);

      await _updateEventReactionCounts(eventId);
    } catch (e) {
      throw Exception('Failed to remove reaction: $e');
    }
  }

  // Get user's reaction for a specific event
  static Future<EventReactionModel?> getUserReactionForEvent(String eventId, String userId) async {
    try {
      final response = await SupabaseService.client
          .from(_reactionTableName)
          .select()
          .eq('event_id', eventId)
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) return null;
      return EventReactionModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get user reaction: $e');
    }
  }

  // Private helper to update event RSVP count
  static Future<void> _updateEventRSVPCount(String eventId) async {
    try {
      final rsvps = await SupabaseService.client
          .from(_rsvpTableName)
          .select('id')
          .eq('event_id', eventId)
          .eq('status', 'going');

      final count = (rsvps as List).length;
      await EventService.updateRsvpCount(eventId, count);
    } catch (e) {
      // Don't throw here, just log the error
      print('Error updating RSVP count: $e');
    }
  }

  // Private helper to update event reaction counts
  static Future<void> _updateEventReactionCounts(String eventId) async {
    try {
      final reactions = await SupabaseService.client
          .from(_reactionTableName)
          .select('reaction_type')
          .eq('event_id', eventId);

      final counts = {"fire": 0, "electric": 0, "legendary": 0};
      for (final reaction in reactions) {
        final type = reaction['reaction_type'] as String;
        if (counts.containsKey(type)) {
          counts[type] = counts[type]! + 1;
        }
      }

      await SupabaseService.client
          .from('events')
          .update({'reactions': counts})
          .eq('id', eventId);
    } catch (e) {
      // Don't throw here, just log the error
      print('Error updating reaction counts: $e');
    }
  }
}
