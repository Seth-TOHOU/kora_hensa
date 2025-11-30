import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

// Gestionnaire pour les messages en arrière-plan
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message: ${message.messageId}');
}

class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final Logger _logger = Logger();

  // Obtenir le token FCM
  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();
      _logger.i('FCM Token: $token');
      return token;
    } catch (e) {
      _logger.e('Erreur lors de la récupération du token FCM: $e');
      return null;
    }
  }

  // Initialiser FCM
  Future<void> initialize({
    required Function(RemoteMessage) onMessage,
    required Function(RemoteMessage) onMessageOpenedApp,
  }) async {
    try {
      // Demander la permission sur iOS
      final NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      _logger.i('Permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        _logger.i('User granted permission');
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        _logger.i('User granted provisional permission');
      } else {
        _logger.w('User declined or has not accepted permission');
        return;
      }

      // Configurer les gestionnaires de messages
      FirebaseMessaging.onMessage.listen(onMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(onMessageOpenedApp);

      // Gestionnaire pour les messages en arrière-plan
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Vérifier si l'app a été ouverte depuis une notification
      final RemoteMessage? initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        onMessageOpenedApp(initialMessage);
      }

      // Obtenir le token
      await getToken();

      // Écouter les changements de token
      _messaging.onTokenRefresh.listen((String token) {
        _logger.i('Token refreshed: $token');
        // Mettre à jour le token dans Firestore
      });
    } catch (e) {
      _logger.e('Erreur lors de l\'initialisation de FCM: $e');
    }
  }

  // S'abonner à un topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      _logger.i('Subscribed to topic: $topic');
    } catch (e) {
      _logger.e('Erreur lors de l\'abonnement au topic: $e');
    }
  }

  // Se désabonner d'un topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      _logger.i('Unsubscribed from topic: $topic');
    } catch (e) {
      _logger.e('Erreur lors du désabonnement du topic: $e');
    }
  }

  // Supprimer le token
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _logger.i('Token deleted');
    } catch (e) {
      _logger.e('Erreur lors de la suppression du token: $e');
    }
  }

  // Configurer les paramètres de notification pour les appareils Apple
  Future<void> setForegroundNotificationPresentationOptions({
    bool alert = true,
    bool badge = true,
    bool sound = true,
  }) async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: alert,
      badge: badge,
      sound: sound,
    );
  }
}