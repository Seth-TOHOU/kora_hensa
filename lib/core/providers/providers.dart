import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/fcm_service.dart';
import '../../features/auth/services/auth_service.dart';
import '../../features/auth/repositories/user_repository.dart';
import '../../features/posts/repositories/post_repository.dart';
import '../../features/events/repositories/event_repository.dart';
import '../../features/chat/repositories/chat_repository.dart';

// Services Providers
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final fcmServiceProvider = Provider<FCMService>((ref) {
  return FCMService();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// SharedPreferences Provider
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

// Repository Providers
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return UserRepository(firestoreService);
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return PostRepository(firestoreService);
});

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return EventRepository(firestoreService);
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return ChatRepository(firestoreService);
});

// Auth State Stream Provider
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Current User Provider
final currentUserProvider = Provider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.currentUser;
});