import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firestore_service.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';

class PostRepository {
  final FirestoreService _firestoreService;

  PostRepository(this._firestoreService);

  // Créer un post
  Future<void> createPost(PostModel post) async {
    await _firestoreService.addDocument(
      collection: AppConstants.postsCollection,
      docId: post.id,
      data: post.toMap(),
    );
  }

  // Obtenir un post par ID
  Future<PostModel?> getPostById(String postId) async {
    final doc = await _firestoreService.getDocument(
      collection: AppConstants.postsCollection,
      docId: postId,
    );

    if (!doc.exists) return null;
    return PostModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  // Stream d'un post
  Stream<PostModel?> postStream(String postId) {
    return _firestoreService
        .documentStream(
          collection: AppConstants.postsCollection,
          docId: postId,
        )
        .map((doc) {
      if (!doc.exists) return null;
      return PostModel.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  // Obtenir le feed (tous les posts)
  Stream<List<PostModel>> getFeedPosts({int limit = 20}) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.postsCollection,
          queryBuilder: (q) => q.orderBy('createdAt', descending: true),
          limit: limit,
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Obtenir les posts d'un utilisateur
  Stream<List<PostModel>> getUserPosts(String userId) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.postsCollection,
          queryBuilder: (q) => q
              .where('authorId', isEqualTo: userId)
              .orderBy('createdAt', descending: true),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Mettre à jour un post
  Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    data['isEdited'] = true;
    await _firestoreService.updateDocument(
      collection: AppConstants.postsCollection,
      docId: postId,
      data: data,
    );
  }

  // Supprimer un post
  Future<void> deletePost(String postId) async {
    // Supprimer aussi les commentaires associés
    final comments = await _firestoreService.getCollection(
      collection: AppConstants.commentsCollection,
      queryBuilder: (q) => q.where('postId', isEqualTo: postId),
    );

    await _firestoreService.batchWrite((batch) async {
      // Supprimer le post
      final postRef = _firestoreService.docRef(
        AppConstants.postsCollection,
        postId,
      );
      batch.delete(postRef);

      // Supprimer tous les commentaires
      for (var doc in comments.docs) {
        batch.delete(doc.reference);
      }
    });
  }

  // Liker un post
  Future<void> likePost(String postId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.postsCollection,
      docId: postId,
      data: {
        'likedBy': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Unliker un post
  Future<void> unlikePost(String postId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.postsCollection,
      docId: postId,
      data: {
        'likedBy': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // COMMENTAIRES

  // Ajouter un commentaire
  Future<void> addComment(CommentModel comment) async {
    await _firestoreService.batchWrite((batch) async {
      // Ajouter le commentaire
      final commentRef = _firestoreService.docRef(
        AppConstants.commentsCollection,
        comment.id,
      );
      batch.set(commentRef, comment.toMap());

      // Incrémenter le compteur de commentaires du post
      final postRef = _firestoreService.docRef(
        AppConstants.postsCollection,
        comment.postId,
      );
      batch.update(postRef, {
        'commentsCount': FieldValue.increment(1),
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // Obtenir les commentaires d'un post
  Stream<List<CommentModel>> getPostComments(String postId) {
    return _firestoreService
        .collectionStream(
          collection: AppConstants.commentsCollection,
          queryBuilder: (q) => q
              .where('postId', isEqualTo: postId)
              .orderBy('createdAt', descending: false),
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => CommentModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Mettre à jour un commentaire
  Future<void> updateComment(String commentId, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    data['isEdited'] = true;
    await _firestoreService.updateDocument(
      collection: AppConstants.commentsCollection,
      docId: commentId,
      data: data,
    );
  }

  // Supprimer un commentaire
  Future<void> deleteComment(String commentId, String postId) async {
    await _firestoreService.batchWrite((batch) async {
      // Supprimer le commentaire
      final commentRef = _firestoreService.docRef(
        AppConstants.commentsCollection,
        commentId,
      );
      batch.delete(commentRef);

      // Décrémenter le compteur de commentaires du post
      final postRef = _firestoreService.docRef(
        AppConstants.postsCollection,
        postId,
      );
      batch.update(postRef, {
        'commentsCount': FieldValue.increment(-1),
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // Liker un commentaire
  Future<void> likeComment(String commentId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.commentsCollection,
      docId: commentId,
      data: {
        'likedBy': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }

  // Unliker un commentaire
  Future<void> unlikeComment(String commentId, String userId) async {
    await _firestoreService.updateDocument(
      collection: AppConstants.commentsCollection,
      docId: commentId,
      data: {
        'likedBy': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.now(),
      },
    );
  }
}