import 'package:popup_app/app/services/supabase_service.dart';
import 'package:popup_app/data/event_model.dart';

class EventService {
  static const String _tableName = 'events';
  
  // Get all active events
  static Future<List<EventModel>> getAllEvents() async {
    try {
      final response = await SupabaseService.client
          .from(_tableName)
          .select()
          .eq('is_active', true)
          .order('starts_at', ascending: true);

      return (response as List)
          .map((event) => EventModel.fromJson(event))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch events: $e');
    }
  }

  // Get events by category
  static Future<List<EventModel>> getEventsByCategory(EventCategory category) async {
    try {
      final response = await SupabaseService.client
          .from(_tableName)
          .select()
          .eq('is_active', true)
          .eq('category', category.name)
          .order('starts_at', ascending: true);

      return (response as List)
          .map((event) => EventModel.fromJson(event))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch events by category: $e');
    }
  }

  // Get events created by a specific user
  static Future<List<EventModel>> getEventsByHost(String hostId) async {
    try {
      final response = await SupabaseService.client
          .from(_tableName)
          .select()
          .eq('host_id', hostId)
          .eq('is_active', true)
          .order('starts_at', ascending: true);

      return (response as List)
          .map((event) => EventModel.fromJson(event))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch events by host: $e');
    }
  }

  // Get a single event by ID
  static Future<EventModel?> getEventById(String eventId) async {
    try {
      final response = await SupabaseService.client
          .from(_tableName)
          .select()
          .eq('id', eventId)
          .single();

      return EventModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch event: $e');
    }
  }

  // Create a new event
  static Future<EventModel> createEvent(EventModel event) async {
    try {
      final eventData = event.toJson();
      eventData.remove('id'); // Let Supabase generate the ID
      
      final response = await SupabaseService.client
          .from(_tableName)
          .insert(eventData)
          .select()
          .single();

      return EventModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create event: $e');
    }
  }

  // Update an existing event
  static Future<EventModel> updateEvent(EventModel event) async {
    try {
      final eventData = event.toJson();
      eventData['updated_at'] = DateTime.now().toIso8601String();
      
      final response = await SupabaseService.client
          .from(_tableName)
          .update(eventData)
          .eq('id', event.id)
          .select()
          .single();

      return EventModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update event: $e');
    }
  }

  // Delete an event (soft delete - set is_active to false)
  static Future<void> deleteEvent(String eventId) async {
    try {
      await SupabaseService.client
          .from(_tableName)
          .update({'is_active': false, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', eventId);
    } catch (e) {
      throw Exception('Failed to delete event: $e');
    }
  }

  // Increment view count for an event
  static Future<void> incrementViewCount(String eventId) async {
    try {
      await SupabaseService.client
          .from(_tableName)
          .update({'view_count': 'view_count + 1'})
          .eq('id', eventId);
    } catch (e) {
      throw Exception('Failed to increment view count: $e');
    }
  }

  // Update RSVP count for an event
  static Future<void> updateRsvpCount(String eventId, int newCount) async {
    try {
      await SupabaseService.client
          .from(_tableName)
          .update({'current_rsvps': newCount})
          .eq('id', eventId);
    } catch (e) {
      throw Exception('Failed to update RSVP count: $e');
    }
  }

  // Get featured events
  static Future<List<EventModel>> getFeaturedEvents() async {
    try {
      final response = await SupabaseService.client
          .from(_tableName)
          .select()
          .eq('is_active', true)
          .eq('is_featured', true)
          .order('starts_at', ascending: true);

      return (response as List)
          .map((event) => EventModel.fromJson(event))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch featured events: $e');
    }
  }

  // Search events by title or description
  static Future<List<EventModel>> searchEvents(String query) async {
    try {
      final response = await SupabaseService.client
          .from(_tableName)
          .select()
          .eq('is_active', true)
          .or('title.ilike.%$query%,description.ilike.%$query%')
          .order('starts_at', ascending: true);

      return (response as List)
          .map((event) => EventModel.fromJson(event))
          .toList();
    } catch (e) {
      throw Exception('Failed to search events: $e');
    }
  }

  // Get upcoming events (events starting within next 24 hours)
  static Future<List<EventModel>> getUpcomingEvents() async {
    try {
      final now = DateTime.now();
      final tomorrow = now.add(const Duration(days: 1));

      final response = await SupabaseService.client
          .from(_tableName)
          .select()
          .eq('is_active', true)
          .gte('starts_at', now.toIso8601String())
          .lte('starts_at', tomorrow.toIso8601String())
          .order('starts_at', ascending: true);

      return (response as List)
          .map((event) => EventModel.fromJson(event))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch upcoming events: $e');
    }
  }
}
