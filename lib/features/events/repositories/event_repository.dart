import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firestore_service.dart';
import '../models/event_model.dart';

class EventRepository {
  final FirestoreService _firestoreService;

  EventRepository(this._firestoreService);

  // Créer un événement
  Future<void> createEvent(EventModel event) async {
    await _firestoreService.addDocument(
      collection: AppConstants.eventsCollection,
      docId: event.id,
      data: event.toMap(),
    );
  }

  // Obtenir un événement par ID
  Future<EventModel?> getEventById(String eventId) async {
    final doc = await _firestoreService.getDocument(
      collection: AppConstants.eventsCollection,
      docId: eventId,
    );

    if (!doc.exists) return null;
    return EventModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  // Stream d'un événement
  Stream<EventModel?> eventStream(String eventId) {
    return _firestoreService
        .documentStream(
          collection: AppConstants.eventsCollection,
          docId: eventId,
        )
        .map((doc) {
      if (!doc.exists) return null;
      return EventModel.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  // Obtenir tous les événements à venir
  Stream<List<EventModel>> getUpcomingEvents() {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.eventsCollection,
          queryBuilder: (q) => q
              .where('startDate', isGreaterThan: Timestamp.now())
              .orderBy('startDate', descending: false),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Obtenir les événements passés
  Stream<List<EventModel>> getPastEvents() {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.eventsCollection,
          queryBuilder: (q) => q
              .where('endDate', isLessThan: Timestamp.now())
              .orderBy('endDate', descending: true),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Obtenir les événements par catégorie
  Stream<List<EventModel>> getEventsByCategory(String category) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.eventsCollection,
          queryBuilder: (q) => q
              .where('category', isEqualTo: category)
              .where('startDate', isGreaterThan: Timestamp.now())
              .orderBy('startDate', descending: false),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Obtenir les événements d'un organisateur
  Stream<List<EventModel>> getOrganizerEvents(String organizerId) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.eventsCollection,
          queryBuilder: (q) => q
              .where('organizerId', isEqualTo: organizerId)
              .orderBy('startDate', descending: true),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Mettre à jour un événement
  Future<void> updateEvent(String eventId, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    await _firestoreService.updateDocument(
      collection: AppConstants.eventsCollection,
      docId: eventId,
      data: data,
    );
  }

  // Supprimer un événement
  Future<void> deleteEvent(String eventId) async {
    await _firestoreService.deleteDocument(
      collection: AppConstants.eventsCollection,
      docId: eventId,
    );
  }

  // Participer à un événement
  Future<void> participateEvent(String eventId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.eventsCollection,
      docId: eventId,
      data: {
        'participantsIds': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Annuler la participation à un événement
  Future<void> cancelParticipation(String eventId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.eventsCollection,
      docId: eventId,
      data: {
        'participantsIds': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Marquer comme intéressé
  Future<void> markInterested(String eventId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.eventsCollection,
      docId: eventId,
      data: {
        'interestedIds': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Retirer l'intérêt
  Future<void> unmarkInterested(String eventId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.eventsCollection,
      docId: eventId,
      data: {
        'interestedIds': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Obtenir les événements auxquels l'utilisateur participe
  Stream<List<EventModel>> getUserParticipatingEvents(String userId) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.eventsCollection,
          queryBuilder: (q) => q
              .where('participantsIds', arrayContains: userId)
              .orderBy('startDate', descending: false),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Rechercher des événements
  Future<List<EventModel>> searchEvents(String query) async {
    final snapshot = await _firestoreService.getCollection(
      collection: AppConstants.eventsCollection,
      queryBuilder: (q) => q
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThan: '${query}z')
          .limit(20),
    );

    return snapshot.docs
        .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }
}