import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/providers/providers.dart';
import '../services/auth_service.dart';
import '../repositories/user_repository.dart';
import '../models/user_model.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  final UserModel? userModel;

  AuthState({
    this.isLoading = false,
    this.error,
    this.userModel,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    UserModel? userModel,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      userModel: userModel ?? this.userModel,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthService _authService;
  final UserRepository _userRepository;

  AuthController(this._authService, this._userRepository) : super(AuthState());

  // Connexion avec email et mot de passe
  Future<void> signInWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.signInWithEmail(email: email, password: password);
      state = state.copyWith(isLoading: false);
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur inattendue est survenue.',
      );
    }
  }

  // Inscription avec email et mot de passe
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String universityLevel,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Créer le compte Firebase Auth
      final userCredential = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );

      // Créer le profil utilisateur dans Firestore
      final user = UserModel(
        id: userCredential.user!.uid,
        email: email,
        displayName: displayName,
        universityLevel: universityLevel,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _userRepository.createUser(user);

      // Mettre à jour le displayName dans Firebase Auth
      await _authService.updateProfile(displayName: displayName);

      state = state.copyWith(isLoading: false);
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur est survenue lors de l\'inscription.',
      );
    }
  }

  // Connexion avec Google
  Future<void> signInWithGoogle({required String universityLevel}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userCredential = await _authService.signInWithGoogle();
      final firebaseUser = userCredential.user!;

      // Vérifier si l'utilisateur existe déjà dans Firestore
      final existingUser = await _userRepository.getUserById(firebaseUser.uid);

      if (existingUser == null) {
        // Créer un nouveau profil utilisateur
        final user = UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email!,
          displayName: firebaseUser.displayName ?? 'Utilisateur',
          photoUrl: firebaseUser.photoURL,
          universityLevel: universityLevel,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _userRepository.createUser(user);
      }

      state = state.copyWith(isLoading: false);
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur est survenue lors de la connexion avec Google.',
      );
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.signOut();
      state = AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur est survenue lors de la déconnexion.',
      );
    }
  }

  // Envoyer un email de réinitialisation de mot de passe
  Future<void> sendPasswordResetEmail(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false);
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur est survenue lors de l\'envoi de l\'email.',
      );
    }
  }

  // Charger le profil utilisateur
  Future<void> loadUserProfile(String userId) async {
    try {
      final userModel = await _userRepository.getUserById(userId);
      state = state.copyWith(userModel: userModel);
    } catch (e) {
      // Ignorer les erreurs
    }
  }

  // Mettre à jour le profil
  Future<void> updateProfile({
    required String userId,
    String? displayName,
    String? bio,
    String? photoUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updates = <String, dynamic>{};
      if (displayName != null) updates['displayName'] = displayName;
      if (bio != null) updates['bio'] = bio;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      await _userRepository.updateUser(userId, updates);

      // Mettre à jour aussi dans Firebase Auth
      if (displayName != null || photoUrl != null) {
        await _authService.updateProfile(
          displayName: displayName,
          photoURL: photoUrl,
        );
      }

      // Recharger le profil
      await loadUserProfile(userId);
      
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur est survenue lors de la mise à jour du profil.',
      );
    }
  }

  // Supprimer le compte
  Future<void> deleteAccount(String userId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Supprimer de Firestore
      await _userRepository.deleteUser(userId);
      // Supprimer de Firebase Auth
      await _authService.deleteAccount();
      state = AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur est survenue lors de la suppression du compte.',
      );
    }
  }
}

// Provider du contrôleur d'authentification
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  final userRepository = ref.watch(userRepositoryProvider);
  return AuthController(authService, userRepository);
});

// Provider du profil utilisateur actuel
final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) {
    return Stream.value(null);
  }
  
  final userRepository = ref.watch(userRepositoryProvider);
  return userRepository.userStream(currentUser.uid);
});