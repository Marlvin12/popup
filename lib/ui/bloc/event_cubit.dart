import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/data/event_model.dart';
import 'package:popup_app/app/services/event_service.dart';
import 'package:popup_app/app/services/rsvp_service.dart';
import 'package:popup_app/data/event_rsvp_model.dart';

part 'event_state.dart';

class EventCubit extends Cubit<EventState> {
  EventCubit() : super(EventInitial());

  void getEvents() async {
    emit(EventLoading());
    try {
      List<EventModel> events = await EventService.getAllEvents();
      
      // If no events from database, fall back to sample data
      if (events.isEmpty) {
        events = _getSampleEvents();
      }
      
      emit(EventLoaded(events: events));
    } catch (e) {
      // On error, fall back to sample data
      try {
        List<EventModel> events = _getSampleEvents();
        emit(EventLoaded(events: events));
      } catch (fallbackError) {
        emit(EventError(message: 'Failed to load events: ${e.toString()}'));
      }
    }
  }

  void filterEvents(String category) async {
    emit(EventLoading());
    try {
      List<EventModel> filteredEvents;
      
      if (category.toLowerCase() == 'all') {
        filteredEvents = await EventService.getAllEvents();
      } else {
        final categoryEnum = EventCategory.values.firstWhere(
          (e) => e.name.toLowerCase() == category.toLowerCase(),
          orElse: () => EventCategory.other,
        );
        filteredEvents = await EventService.getEventsByCategory(categoryEnum);
      }
      
      // If no events from database, fall back to sample data
      if (filteredEvents.isEmpty) {
        List<EventModel> allEvents = _getSampleEvents();
        filteredEvents = category.toLowerCase() == 'all' 
            ? allEvents 
            : allEvents.where((event) => 
                event.category.name.toLowerCase() == category.toLowerCase()).toList();
      }
      
      emit(EventLoaded(events: filteredEvents));
    } catch (e) {
      emit(EventError(message: 'Failed to filter events: ${e.toString()}'));
    }
  }

  void toggleRSVP(String eventId) async {
    try {
      if (state is EventLoaded) {
        // Try to RSVP through the service
        await RSVPService.rsvpToEvent(eventId, RSVPStatus.going);
        
        // Refresh events to get updated counts from database
        getEvents();
      }
    } catch (e) {
      // Fallback to local update if service fails
      if (state is EventLoaded) {
        final currentState = state as EventLoaded;
        final updatedEvents = currentState.events.map((event) {
          if (event.id == eventId) {
            return EventModel(
              id: event.id,
              hostId: event.hostId,
              title: event.title,
              description: event.description,
              category: event.category,
              locationName: event.locationName,
              coordinates: event.coordinates,
              campusZone: event.campusZone,
              startsAt: event.startsAt,
              endsAt: event.endsAt,
              durationMinutes: event.durationMinutes,
              maxCapacity: event.maxCapacity,
              currentRsvps: event.currentRsvps + 1,
              viewCount: event.viewCount,
              heatScore: event.heatScore,
              coverImageUrl: event.coverImageUrl,
              reactions: event.reactions,
              isActive: event.isActive,
              isFeatured: event.isFeatured,
              isExclusive: event.isExclusive,
              createdAt: event.createdAt,
              updatedAt: DateTime.now(),
              creatorName: event.creatorName,
              creatorAvatar: event.creatorAvatar,
              imageHash: event.imageHash,
              tags: event.tags,
              gradient: event.gradient,
            );
          }
          return event;
        }).toList();
        emit(EventLoaded(events: updatedEvents));
      }
    }
  }

  // Add new methods for database operations
  void searchEvents(String query) async {
    if (query.trim().isEmpty) {
      getEvents();
      return;
    }

    emit(EventLoading());
    try {
      List<EventModel> events = await EventService.searchEvents(query);
      emit(EventLoaded(events: events));
    } catch (e) {
      emit(EventError(message: 'Failed to search events: ${e.toString()}'));
    }
  }

  void getFeaturedEvents() async {
    emit(EventLoading());
    try {
      List<EventModel> events = await EventService.getFeaturedEvents();
      if (events.isEmpty) {
        events = _getSampleEvents().take(3).toList();
      }
      emit(EventLoaded(events: events));
    } catch (e) {
      emit(EventError(message: 'Failed to load featured events: ${e.toString()}'));
    }
  }

  void getUpcomingEvents() async {
    emit(EventLoading());
    try {
      List<EventModel> events = await EventService.getUpcomingEvents();
      if (events.isEmpty) {
        events = _getSampleEvents().take(5).toList();
      }
      emit(EventLoaded(events: events));
    } catch (e) {
      emit(EventError(message: 'Failed to load upcoming events: ${e.toString()}'));
    }
  }

  void createEvent(EventModel event) async {
    emit(EventLoading());
    try {
      await EventService.createEvent(event);
      getEvents(); // Refresh events list
    } catch (e) {
      emit(EventError(message: 'Failed to create event: ${e.toString()}'));
    }
  }

  List<EventModel> _getSampleEvents() {
    final now = DateTime.now();
    return [
      EventModel(
        id: '1',
        hostId: 'sample-host-1',
        title: 'Glow Paint Party',
        description: 'Epic glow paint party with DJ sets, neon drinks, and free face painting! Come dressed in white for maximum glow effect.',
        category: EventCategory.party,
        locationName: 'Student Union - Main Hall',
        coordinates: {'lat': 40.7128, 'lng': -74.0060},
        campusZone: 'Central Campus',
        startsAt: now.add(const Duration(minutes: 45)),
        endsAt: now.add(const Duration(hours: 3)),
        maxCapacity: 300,
        currentRsvps: 247,
        viewCount: 1250,
        heatScore: 95.0,
        coverImageUrl: 'assets/images/img_post_1.jpeg',
        reactions: {"fire": 45, "electric": 32, "legendary": 18},
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        creatorName: 'Campus Events',
        creatorAvatar: 'assets/images/img_profile.jpeg',
        imageHash: 'LKO2?U%2Tw=w]~RBVZRi};RPxuwH',
        tags: ['party', 'music', 'free'],
        gradient: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
      ),
      EventModel(
        id: '2',
        hostId: 'sample-host-2',
        title: 'Free Tacos & Study Session',
        description: 'Free tacos while studying! Bring your textbooks and appetite. First come, first served.',
        category: EventCategory.food,
        locationName: 'Library - Study Commons',
        coordinates: {'lat': 40.7130, 'lng': -74.0065},
        campusZone: 'Academic Zone',
        startsAt: now.add(const Duration(minutes: 120)),
        endsAt: now.add(const Duration(hours: 4)),
        maxCapacity: 150,
        currentRsvps: 89,
        viewCount: 567,
        heatScore: 78.0,
        coverImageUrl: 'assets/images/img_post_2.jpeg',
        reactions: {"fire": 23, "electric": 15, "legendary": 8},
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 1)),
        creatorName: 'Student Government',
        creatorAvatar: 'assets/images/img_profile.jpeg',
        imageHash: 'L6PZfSi_.AyE_3t7t7R**0o#DgR4',
        tags: ['food', 'study', 'free'],
        gradient: 'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)',
      ),
      EventModel(
        id: '3',
        hostId: 'sample-host-3',
        title: 'Pickup Basketball',
        description: 'Casual pickup basketball game. All skill levels welcome! Bring water bottle.',
        category: EventCategory.sports,
        locationName: 'Rec Center - Court 2',
        coordinates: {'lat': 40.7125, 'lng': -74.0055},
        campusZone: 'Recreation Area',
        startsAt: now.add(const Duration(minutes: 30)),
        endsAt: now.add(const Duration(hours: 2)),
        currentRsvps: 12,
        viewCount: 234,
        heatScore: 45.0,
        coverImageUrl: 'assets/images/img_post_3.jpeg',
        reactions: {"fire": 8, "electric": 12, "legendary": 3},
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(minutes: 30)),
        creatorName: 'Rec Center',
        creatorAvatar: 'assets/images/img_profile.jpeg',
        imageHash: 'L5H2EC=PM+yV_3t7t7R**0o#DgR4',
        tags: ['sports', 'casual', 'fitness'],
        gradient: 'linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)',
      ),
      EventModel(
        id: '4',
        hostId: 'sample-host-4',
        title: 'Coffee & Code Meetup',
        description: 'Weekly coding meetup with free coffee and snacks. Working on various projects together.',
        category: EventCategory.study,
        locationName: 'Engineering Building - Room 201',
        coordinates: {'lat': 40.7135, 'lng': -74.0050},
        campusZone: 'Engineering Quad',
        startsAt: now.add(const Duration(minutes: 90)),
        endsAt: now.add(const Duration(hours: 3)),
        maxCapacity: 50,
        currentRsvps: 34,
        viewCount: 456,
        heatScore: 65.0,
        coverImageUrl: 'assets/images/img_post_1.jpeg',
        reactions: {"fire": 12, "electric": 25, "legendary": 7},
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(hours: 6)),
        creatorName: 'CS Club',
        creatorAvatar: 'assets/images/img_profile.jpeg',
        imageHash: 'LKO2?U%2Tw=w]~RBVZRi};RPxuwH',
        tags: ['tech', 'coffee', 'coding'],
        gradient: 'linear-gradient(135deg, #43e97b 0%, #38f9d7 100%)',
      ),
    ];
  }
}
