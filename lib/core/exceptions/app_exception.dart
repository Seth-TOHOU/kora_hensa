class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => message;
}

class AuthException extends AppException {
  AuthException(super.message, {super.code});

  factory AuthException.fromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return AuthException('L\'adresse email est invalide.');
      case 'user-disabled':
        return AuthException('Ce compte a été désactivé.');
      case 'user-not-found':
        return AuthException('Aucun compte trouvé avec cet email.');
      case 'wrong-password':
        return AuthException('Mot de passe incorrect.');
      case 'email-already-in-use':
        return AuthException('Un compte existe déjà avec cet email.');
      case 'weak-password':
        return AuthException('Le mot de passe doit contenir au moins 6 caractères.');
      case 'operation-not-allowed':
        return AuthException('Cette opération n\'est pas autorisée.');
      case 'too-many-requests':
        return AuthException('Trop de tentatives. Réessayez plus tard.');
      case 'account-exists-with-different-credential':
        return AuthException('Un compte existe déjà avec un autre mode de connexion.');
      case 'invalid-credential':
        return AuthException('Les identifiants sont invalides ou ont expiré.');
      case 'network-request-failed':
        return AuthException('Erreur de connexion. Vérifiez votre connexion internet.');
      default:
        return AuthException('Une erreur est survenue lors de l\'authentification.', code: code);
    }
  }
}

class FirestoreException extends AppException {
  FirestoreException(super.message, {super.code});

  factory FirestoreException.fromCode(String code) {
    switch (code) {
      case 'permission-denied':
        return FirestoreException('Vous n\'avez pas les permissions nécessaires.');
      case 'not-found':
        return FirestoreException('Document introuvable.');
      case 'already-exists':
        return FirestoreException('Ce document existe déjà.');
      case 'unavailable':
        return FirestoreException('Service temporairement indisponible.');
      case 'deadline-exceeded':
        return FirestoreException('Délai d\'attente dépassé.');
      default:
        return FirestoreException('Une erreur est survenue.', code: code);
    }
  }
}

class StorageException extends AppException {
  StorageException(super.message, {super.code});

  factory StorageException.fromCode(String code) {
    switch (code) {
      case 'object-not-found':
        return StorageException('Fichier introuvable.');
      case 'unauthorized':
        return StorageException('Vous n\'êtes pas autorisé à accéder à ce fichier.');
      case 'canceled':
        return StorageException('Téléchargement annulé.');
      case 'unknown':
        return StorageException('Une erreur inconnue est survenue.');
      default:
        return StorageException('Erreur de stockage.', code: code);
    }
  }
}

class NetworkException extends AppException {
  NetworkException(super.message);
}

class ValidationException extends AppException {
  ValidationException(super.message);
}