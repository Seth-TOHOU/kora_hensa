import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firestore_service.dart';
import '../models/user_model.dart';

class UserRepository {
  final FirestoreService _firestoreService;

  UserRepository(this._firestoreService);

  // Créer un utilisateur
  Future<void> createUser(UserModel user) async {
    await _firestoreService.addDocument(
      collection: AppConstants.usersCollection,
      docId: user.id,
      data: user.toMap(),
    );
  }

  // Obtenir un utilisateur par ID
  Future<UserModel?> getUserById(String userId) async {
    final doc = await _firestoreService.getDocument(
      collection: AppConstants.usersCollection,
      docId: userId,
    );

    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  // Stream d'un utilisateur
  Stream<UserModel?> userStream(String userId) {
    return _firestoreService
        .documentStream(
          collection: AppConstants.usersCollection,
          docId: userId,
        )
        .map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  // Mettre à jour un utilisateur
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    await _firestoreService.updateDocument(
      collection: AppConstants.usersCollection,
      docId: userId,
      data: data,
    );
  }

  // Mettre à jour le token FCM
  Future<void> updateFCMToken(String userId, String token) async {
    await updateUser(userId, {'fcmToken': token});
  }

  // Mettre à jour le thème
  Future<void> updateTheme(String userId, bool isDarkMode) async {
    await updateUser(userId, {'isDarkMode': isDarkMode});
  }

  // Suivre un utilisateur
  Future<void> followUser(String currentUserId, String targetUserId) async {
    await _firestoreService.batchWrite((batch) async {
      // Ajouter à la liste des following de l'utilisateur courant
      final currentUserRef = _firestoreService.docRef(
        AppConstants.usersCollection,
        currentUserId,
      );
      batch.update(currentUserRef, {
        'followingIds': FieldValue.arrayUnion([targetUserId]),
        'updatedAt': Timestamp.now(),
      });

      // Ajouter à la liste des followers de l'utilisateur cible
      final targetUserRef = _firestoreService.docRef(
        AppConstants.usersCollection,
        targetUserId,
      );
      batch.update(targetUserRef, {
        'followersIds': FieldValue.arrayUnion([currentUserId]),
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // Ne plus suivre un utilisateur
  Future<void> unfollowUser(String currentUserId, String targetUserId) async {
    await _firestoreService.batchWrite((batch) async {
      // Retirer de la liste des following de l'utilisateur courant
      final currentUserRef = _firestoreService.docRef(
        AppConstants.usersCollection,
        currentUserId,
      );
      batch.update(currentUserRef, {
        'followingIds': FieldValue.arrayRemove([targetUserId]),
        'updatedAt': Timestamp.now(),
      });

      // Retirer de la liste des followers de l'utilisateur cible
      final targetUserRef = _firestoreService.docRef(
        AppConstants.usersCollection,
        targetUserId,
      );
      batch.update(targetUserRef, {
        'followersIds': FieldValue.arrayRemove([currentUserId]),
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // Rechercher des utilisateurs
  Future<List<UserModel>> searchUsers(String query) async {
    final snapshot = await _firestoreService.getCollection(
      collection: AppConstants.usersCollection,
      queryBuilder: (q) => q
          .where('displayName', isGreaterThanOrEqualTo: query)
          .where('displayName', isLessThan: '${query}z')
          .limit(20),
    );

    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  // Obtenir les utilisateurs par niveau universitaire
  Future<List<UserModel>> getUsersByLevel(String level) async {
    final snapshot = await _firestoreService.getCollection(
      collection: AppConstants.usersCollection,
      queryBuilder: (q) => q.where('universityLevel', isEqualTo: level).limit(50),
    );

    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  // Supprimer un utilisateur
  Future<void> deleteUser(String userId) async {
    await _firestoreService.deleteDocument(
      collection: AppConstants.usersCollection,
      docId: userId,
    );
  }

  // Vérifier si un email existe déjà
  Future<bool> emailExists(String email) async {
    final snapshot = await _firestoreService.getCollection(
      collection: AppConstants.usersCollection,
      queryBuilder: (q) => q.where('email', isEqualTo: email).limit(1),
    );

    return snapshot.docs.isNotEmpty;
  }
}