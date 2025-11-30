import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/storage_service.dart';
import '../repositories/event_repository.dart';
import '../models/event_model.dart';

class EventState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  EventState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  EventState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return EventState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class EventController extends StateNotifier<EventState> {
  final EventRepository _eventRepository;
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  EventController(this._eventRepository, this._storageService) : super(EventState());

  // Créer un événement
  Future<void> createEvent({
    required String organizerId,
    required String organizerName,
    required String title,
    required String description,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    required String category,
    int maxParticipants = 100,
    bool isPublic = true,
    File? image,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Upload de l'image si présente
      String? imageUrl;
      if (image != null) {
        imageUrl = await _storageService.uploadFile(
          file: image,
          path: AppConstants.eventImagesPath,
        );
      }

      // Créer l'événement
      final event = EventModel(
        id: _uuid.v4(),
        title: title,
        description: description,
        imageUrl: imageUrl,
        location: location,
        startDate: startDate,
        endDate: endDate,
        organizerId: organizerId,
        organizerName: organizerName,
        category: category,
        maxParticipants: maxParticipants,
        isPublic: isPublic,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _eventRepository.createEvent(event);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Événement créé avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création de l\'événement.',
      );
    }
  }

  // Mettre à jour un événement
  Future<void> updateEvent({
    required String eventId,
    String? title,
    String? description,
    String? location,
    DateTime? startDate,
    DateTime? endDate,
    String? category,
    int? maxParticipants,
    bool? isPublic,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updates = <String, dynamic>{};
      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (location != null) updates['location'] = location;
      if (startDate != null) updates['startDate'] = startDate;
      if (endDate != null) updates['endDate'] = endDate;
      if (category != null) updates['category'] = category;
      if (maxParticipants != null) updates['maxParticipants'] = maxParticipants;
      if (isPublic != null) updates['isPublic'] = isPublic;

      await _eventRepository.updateEvent(eventId, updates);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Événement mis à jour avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la mise à jour de l\'événement.',
      );
    }
  }

  // Supprimer un événement
  Future<void> deleteEvent(String eventId, String? imageUrl) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Supprimer l'image si présente
      if (imageUrl != null) {
        await _storageService.deleteFile(imageUrl);
      }

      // Supprimer l'événement
      await _eventRepository.deleteEvent(eventId);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Événement supprimé avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la suppression de l\'événement.',
      );
    }
  }

  // Participer à un événement
  Future<void> participateEvent(String eventId, String userId) async {
    try {
      await _eventRepository.participateEvent(eventId, userId);
      state = state.copyWith(successMessage: 'Participation confirmée !');
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la participation.');
    }
  }

  // Annuler la participation
  Future<void> cancelParticipation(String eventId, String userId) async {
    try {
      await _eventRepository.cancelParticipation(eventId, userId);
      state = state.copyWith(successMessage: 'Participation annulée.');
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de l\'annulation.');
    }
  }

  // Marquer comme intéressé
  Future<void> markInterested(String eventId, String userId) async {
    try {
      await _eventRepository.markInterested(eventId, userId);
    } catch (e) {
      state = state.copyWith(error: 'Erreur.');
    }
  }

  // Retirer l'intérêt
  Future<void> unmarkInterested(String eventId, String userId) async {
    try {
      await _eventRepository.unmarkInterested(eventId, userId);
    } catch (e) {
      state = state.copyWith(error: 'Erreur.');
    }
  }

  // Réinitialiser les messages
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

// Provider du contrôleur d'événements
final eventControllerProvider = StateNotifierProvider<EventController, EventState>((ref) {
  final eventRepository = ref.watch(eventRepositoryProvider);
  final storageService = ref.watch(storageServiceProvider);
  return EventController(eventRepository, storageService);
});

// Provider des événements à venir
final upcomingEventsProvider = StreamProvider<List<EventModel>>((ref) {
  final eventRepository = ref.watch(eventRepositoryProvider);
  return eventRepository.getUpcomingEvents();
});

// Provider des événements passés
final pastEventsProvider = StreamProvider<List<EventModel>>((ref) {
  final eventRepository = ref.watch(eventRepositoryProvider);
  return eventRepository.getPastEvents();
});

// Provider d'un événement spécifique
final eventProvider = StreamProvider.family<EventModel?, String>((ref, eventId) {
  final eventRepository = ref.watch(eventRepositoryProvider);
  return eventRepository.eventStream(eventId);
});

// Provider des événements par catégorie
final eventsByCategoryProvider = StreamProvider.family<List<EventModel>, String>((ref, category) {
  final eventRepository = ref.watch(eventRepositoryProvider);
  return eventRepository.getEventsByCategory(category);
});

// Provider des événements de l'utilisateur
final userEventsProvider = StreamProvider.family<List<EventModel>, String>((ref, userId) {
  final eventRepository = ref.watch(eventRepositoryProvider);
  return eventRepository.getUserParticipatingEvents(userId);
});