import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/storage_service.dart';
import '../repositories/chat_repository.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../../salons/models/salon_model.dart';

class ChatState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  ChatState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  ChatState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class ChatController extends StateNotifier<ChatState> {
  final ChatRepository _chatRepository;
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  ChatController(this._chatRepository, this._storageService) : super(ChatState());

  // Obtenir ou créer une conversation directe
  Future<String?> getOrCreateDirectConversation({
    required String userId1,
    required String userId2,
    required Map<String, dynamic> user1Details,
    required Map<String, dynamic> user2Details,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final conversationId = await _chatRepository.getOrCreateDirectConversation(
        userId1,
        userId2,
        user1Details,
        user2Details,
      );
      state = state.copyWith(isLoading: false);
      return conversationId;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création de la conversation.',
      );
      return null;
    }
  }

  // Envoyer un message
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String content,
    MessageType type = MessageType.text,
    File? file,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      String? fileUrl;
      
      // Upload du fichier si présent
      if (file != null && type != MessageType.text) {
        fileUrl = await _storageService.uploadFile(
          file: file,
          path: AppConstants.chatImagesPath,
        );
      }

      // Créer le message
      final message = MessageModel(
        id: _uuid.v4(),
        conversationId: conversationId,
        senderId: senderId,
        senderName: senderName,
        senderPhotoUrl: senderPhotoUrl,
        content: content,
        type: type,
        fileUrl: fileUrl,
        readBy: [senderId],
        createdAt: DateTime.now(),
      );

      await _chatRepository.sendMessage(message);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'envoi du message.',
      );
    }
  }

  // Supprimer un message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _chatRepository.deleteMessage(messageId);
      state = state.copyWith(successMessage: 'Message supprimé.');
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la suppression du message.');
    }
  }

  // Marquer les messages comme lus
  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    try {
      await _chatRepository.markMessagesAsRead(conversationId, userId);
    } catch (e) {
      // Ignorer silencieusement
    }
  }

  // SALONS

  // Créer un salon
  Future<void> createSalon({
    required String name,
    required String description,
    required String universityLevel,
    required String creatorId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final salon = SalonModel(
        id: _uuid.v4(),
        name: name,
        description: description,
        universityLevel: universityLevel,
        memberIds: [creatorId],
        adminIds: [creatorId],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _chatRepository.createSalon(salon);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Salon créé avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création du salon.',
      );
    }
  }

  // Rejoindre un salon
  Future<void> joinSalon(String salonId, String userId) async {
    try {
      await _chatRepository.joinSalon(salonId, userId);
      state = state.copyWith(successMessage: 'Vous avez rejoint le salon !');
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la jonction au salon.');
    }
  }

  // Quitter un salon
  Future<void> leaveSalon(String salonId, String userId) async {
    try {
      await _chatRepository.leaveSalon(salonId, userId);
      state = state.copyWith(successMessage: 'Vous avez quitté le salon.');
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la sortie du salon.');
    }
  }

  // Envoyer un message dans un salon
  Future<void> sendSalonMessage({
    required String salonId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String content,
    MessageType type = MessageType.text,
    File? file,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      String? fileUrl;
      
      // Upload du fichier si présent
      if (file != null && type != MessageType.text) {
        fileUrl = await _storageService.uploadFile(
          file: file,
          path: AppConstants.chatImagesPath,
        );
      }

      // Créer le message
      final message = MessageModel(
        id: _uuid.v4(),
        conversationId: salonId,
        senderId: senderId,
        senderName: senderName,
        senderPhotoUrl: senderPhotoUrl,
        content: content,
        type: type,
        fileUrl: fileUrl,
        createdAt: DateTime.now(),
      );

      await _chatRepository.sendSalonMessage(message, salonId);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'envoi du message.',
      );
    }
  }

  // Réinitialiser les messages
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

// Provider du contrôleur de chat
final chatControllerProvider = StateNotifierProvider<ChatController, ChatState>((ref) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  final storageService = ref.watch(storageServiceProvider);
  return ChatController(chatRepository, storageService);
});

// Provider des conversations d'un utilisateur
final userConversationsProvider = StreamProvider.family<List<ConversationModel>, String>((ref, userId) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  return chatRepository.getUserConversations(userId);
});

// Provider des messages d'une conversation
final conversationMessagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, conversationId) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  return chatRepository.getConversationMessages(conversationId);
});

// Provider des salons par niveau
final salonsByLevelProvider = StreamProvider.family<List<SalonModel>, String>((ref, level) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  return chatRepository.getSalonsByLevel(level);
});

// Provider de tous les salons
final allSalonsProvider = StreamProvider<List<SalonModel>>((ref) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  return chatRepository.getAllSalons();
});

// Provider des messages d'un salon
final salonMessagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, salonId) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  return chatRepository.getSalonMessages(salonId);
});