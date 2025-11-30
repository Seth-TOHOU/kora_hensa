import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firestore_service.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../../salons/models/salon_model.dart';

class ChatRepository {
  final FirestoreService _firestoreService;

  ChatRepository(this._firestoreService);

  // CONVERSATIONS

  // Créer ou obtenir une conversation directe
  Future<String> getOrCreateDirectConversation(
    String userId1,
    String userId2,
    Map<String, dynamic> user1Details,
    Map<String, dynamic> user2Details,
  ) async {
    // Chercher une conversation existante
    final snapshot = await _firestoreService.getCollection(
      collection: AppConstants.conversationsCollection,
      queryBuilder: (q) => q
          .where('type', isEqualTo: 'direct')
          .where('participantIds', arrayContains: userId1),
    );

    for (var doc in snapshot.docs) {
      final conv = ConversationModel.fromMap(doc.data() as Map<String, dynamic>);
      if (conv.participantIds.contains(userId2)) {
        return conv.id;
      }
    }

    // Créer une nouvelle conversation
    final conversationId = _firestoreService.collectionRef(
      AppConstants.conversationsCollection,
    ).doc().id;

    final conversation = ConversationModel(
      id: conversationId,
      type: ConversationType.direct,
      participantIds: [userId1, userId2],
      participantDetails: {
        userId1: user1Details,
        userId2: user2Details,
      },
      unreadCounts: {userId1: 0, userId2: 0},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _firestoreService.addDocument(
      collection: AppConstants.conversationsCollection,
      docId: conversationId,
      data: conversation.toMap(),
    );

    return conversationId;
  }

  // Obtenir les conversations d'un utilisateur
  Stream<List<ConversationModel>> getUserConversations(String userId) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.conversationsCollection,
          queryBuilder: (q) => q
              .where('participantIds', arrayContains: userId)
              .orderBy('updatedAt', descending: true),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => ConversationModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Mettre à jour une conversation
  Future<void> updateConversation(
    String conversationId,
    Map<String, dynamic> data,
  ) async {
    data['updatedAt'] = Timestamp.now();
    await _firestoreService.updateDocument(
      collection: AppConstants.conversationsCollection,
      docId: conversationId,
      data: data,
    );
  }

  // Marquer les messages comme lus
  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    await updateConversation(conversationId, {
      'unreadCounts.$userId': 0,
    });
  }

  // MESSAGES

  // Envoyer un message
  Future<void> sendMessage(MessageModel message) async {
    await _firestoreService.batchWrite((batch) async {
      // Ajouter le message
      final messageRef = _firestoreService.docRef(
        AppConstants.messagesCollection,
        message.id,
      );
      batch.set(messageRef, message.toMap());

      // Mettre à jour la conversation
      final conversationRef = _firestoreService.docRef(
        AppConstants.conversationsCollection,
        message.conversationId,
      );

      // Récupérer la conversation pour obtenir les participants
      final convDoc = await conversationRef.get();
      final conv = ConversationModel.fromMap(convDoc.data() as Map<String, dynamic>);

      final unreadCounts = Map<String, int>.from(conv.unreadCounts);
      for (var participantId in conv.participantIds) {
        if (participantId != message.senderId) {
          unreadCounts[participantId] = (unreadCounts[participantId] ?? 0) + 1;
        }
      }

      batch.update(conversationRef, {
        'lastMessageContent': message.content,
        'lastMessageTime': Timestamp.fromDate(message.createdAt),
        'lastMessageSenderId': message.senderId,
        'unreadCounts': unreadCounts,
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // Obtenir les messages d'une conversation
  Stream<List<MessageModel>> getConversationMessages(String conversationId) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.messagesCollection,
          queryBuilder: (q) => q
              .where('conversationId', isEqualTo: conversationId)
              .orderBy('createdAt', descending: true)
              .limit(AppConstants.messagesPerPage),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Supprimer un message
  Future<void> deleteMessage(String messageId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.messagesCollection,
      docId: messageId,
      data: {
        'isDeleted': true,
        'content': 'Ce message a été supprimé',
      },
    );
  }

  // SALONS

  // Créer un salon
  Future<void> createSalon(SalonModel salon) async {
    await _firestoreService.addDocument(
      collection: AppConstants.salonsCollection,
      docId: salon.id,
      data: salon.toMap(),
    );
  }

  // Obtenir les salons par niveau universitaire
  Stream<List<SalonModel>> getSalonsByLevel(String level) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.salonsCollection,
          queryBuilder: (q) => q
              .where('universityLevel', isEqualTo: level)
              .orderBy('updatedAt', descending: true),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => SalonModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Obtenir tous les salons
  Stream<List<SalonModel>> getAllSalons() {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.salonsCollection,
          queryBuilder: (q) => q.orderBy('updatedAt', descending: true),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => SalonModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Rejoindre un salon
  Future<void> joinSalon(String salonId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.salonsCollection,
      docId: salonId,
      data: {
        'memberIds': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Quitter un salon
  Future<void> leaveSalon(String salonId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.salonsCollection,
      docId: salonId,
      data: {
        'memberIds': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Obtenir les messages d'un salon
  Stream<List<MessageModel>> getSalonMessages(String salonId) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.messagesCollection,
          queryBuilder: (q) => q
              .where('conversationId', isEqualTo: salonId)
              .orderBy('createdAt', descending: true)
              .limit(AppConstants.messagesPerPage),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Envoyer un message dans un salon
  Future<void> sendSalonMessage(MessageModel message, String salonId) async {
    await _firestoreService.batchWrite((batch) async {
      // Ajouter le message
      final messageRef = _firestoreService.docRef(
        AppConstants.messagesCollection,
        message.id,
      );
      batch.set(messageRef, message.toMap());

      // Mettre à jour le salon
      final salonRef = _firestoreService.docRef(
        AppConstants.salonsCollection,
        salonId,
      );
      batch.update(salonRef, {
        'lastMessageContent': message.content,
        'lastMessageTime': Timestamp.fromDate(message.createdAt),
        'lastMessageSenderId': message.senderId,
        'updatedAt': Timestamp.now(),
      });
    });
  }
}