import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/storage_service.dart';
import '../repositories/post_repository.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';

class PostState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  PostState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  PostState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return PostState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class PostController extends StateNotifier<PostState> {
  final PostRepository _postRepository;
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  PostController(this._postRepository, this._storageService) : super(PostState());

  // Créer un post
  Future<void> createPost({
    required String authorId,
    required String authorName,
    String? authorPhotoUrl,
    required String content,
    List<File>? images,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Upload des images si présentes
      List<String> imageUrls = [];
      if (images != null && images.isNotEmpty) {
        imageUrls = await _storageService.uploadMultipleFiles(
          files: images,
          path: AppConstants.postImagesPath,
        );
      }

      // Créer le post
      final post = PostModel(
        id: _uuid.v4(),
        authorId: authorId,
        authorName: authorName,
        authorPhotoUrl: authorPhotoUrl,
        content: content,
        imageUrls: imageUrls,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _postRepository.createPost(post);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Publication créée avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création de la publication.',
      );
    }
  }

  // Mettre à jour un post
  Future<void> updatePost({
    required String postId,
    required String content,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _postRepository.updatePost(postId, {'content': content});
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Publication mise à jour avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la mise à jour de la publication.',
      );
    }
  }

  // Supprimer un post
  Future<void> deletePost(String postId, List<String> imageUrls) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Supprimer les images
      if (imageUrls.isNotEmpty) {
        await _storageService.deleteMultipleFiles(imageUrls);
      }

      // Supprimer le post
      await _postRepository.deletePost(postId);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Publication supprimée avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la suppression de la publication.',
      );
    }
  }

  // Liker un post
  Future<void> likePost(String postId, String userId) async {
    try {
      await _postRepository.likePost(postId, userId);
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors du like.');
    }
  }

  // Unliker un post
  Future<void> unlikePost(String postId, String userId) async {
    try {
      await _postRepository.unlikePost(postId, userId);
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors du unlike.');
    }
  }

  // Ajouter un commentaire
  Future<void> addComment({
    required String postId,
    required String authorId,
    required String authorName,
    String? authorPhotoUrl,
    required String content,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final comment = CommentModel(
        id: _uuid.v4(),
        postId: postId,
        authorId: authorId,
        authorName: authorName,
        authorPhotoUrl: authorPhotoUrl,
        content: content,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _postRepository.addComment(comment);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Commentaire ajouté avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'ajout du commentaire.',
      );
    }
  }

  // Mettre à jour un commentaire
  Future<void> updateComment({
    required String commentId,
    required String content,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _postRepository.updateComment(commentId, {'content': content});
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Commentaire mis à jour avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la mise à jour du commentaire.',
      );
    }
  }

  // Supprimer un commentaire
  Future<void> deleteComment(String commentId, String postId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _postRepository.deleteComment(commentId, postId);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Commentaire supprimé avec succès !',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la suppression du commentaire.',
      );
    }
  }

  // Liker un commentaire
  Future<void> likeComment(String commentId, String userId) async {
    try {
      await _postRepository.likeComment(commentId, userId);
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors du like.');
    }
  }

  // Unliker un commentaire
  Future<void> unlikeComment(String commentId, String userId) async {
    try {
      await _postRepository.unlikeComment(commentId, userId);
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors du unlike.');
    }
  }

  // Réinitialiser les messages
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

// Provider du contrôleur de posts
final postControllerProvider = StateNotifierProvider<PostController, PostState>((ref) {
  final postRepository = ref.watch(postRepositoryProvider);
  final storageService = ref.watch(storageServiceProvider);
  return PostController(postRepository, storageService);
});

// Provider du feed (tous les posts)
final feedPostsProvider = StreamProvider<List<PostModel>>((ref) {
  final postRepository = ref.watch(postRepositoryProvider);
  return postRepository.getFeedPosts();
});

// Provider des posts d'un utilisateur
final userPostsProvider = StreamProvider.family<List<PostModel>, String>((ref, userId) {
  final postRepository = ref.watch(postRepositoryProvider);
  return postRepository.getUserPosts(userId);
});

// Provider d'un post spécifique
final postProvider = StreamProvider.family<PostModel?, String>((ref, postId) {
  final postRepository = ref.watch(postRepositoryProvider);
  return postRepository.postStream(postId);
});

// Provider des commentaires d'un post
final postCommentsProvider = StreamProvider.family<List<CommentModel>, String>((ref, postId) {
  final postRepository = ref.watch(postRepositoryProvider);
  return postRepository.getPostComments(postId);
});