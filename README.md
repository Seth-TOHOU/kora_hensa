# Kora - Réseau Social Universitaire (MVP)

![Flutter](https://img.shields.io/badge/Flutter-3.24%2B-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Latest-FFCA28?logo=firebase)
![Riverpod](https://img.shields.io/badge/Riverpod-2.5%2B-5C2D91)

Kora est un réseau social dédié aux étudiants universitaires, permettant de se connecter, partager et organiser des événements au sein de leur communauté académique.

## 📱 Fonctionnalités

### Authentification
- ✅ Connexion par Email/Mot de passe
- ✅ Connexion Google Sign-In
- ✅ Inscription avec sélection du niveau (L1/L2/L3)
- ✅ Réinitialisation de mot de passe
- ✅ Onboarding pour nouveaux utilisateurs

### Publications
- ✅ Créer des posts avec texte et images
- ✅ Like/Unlike sur posts et commentaires
- ✅ Système de commentaires
- ✅ Feed en temps réel
- ✅ Upload d'images multiples

### Salons (Chat de groupe par niveau)
- ✅ Salons L1, L2, L3
- ✅ Chat en temps réel
- ✅ Création de salons personnalisés
- ✅ Gestion des membres

### Messages Privés (DM)
- ✅ Conversations privées
- ✅ Messages en temps réel
- ✅ Indicateurs de messages non lus
- ✅ Support texte et images

### Événements
- ✅ Créer et gérer des événements
- ✅ Système de participation
- ✅ Marquer comme intéressé
- ✅ Catégories personnalisées
- ✅ Limitation du nombre de participants

### Profil
- ✅ Profil personnalisé avec avatar
- ✅ Bio et informations
- ✅ Système de follow/unfollow
- ✅ Statistiques (posts, abonnés, abonnements)

### Thème
- ✅ Mode Light/Dark
- ✅ Persistance locale (SharedPreferences)
- ✅ Synchronisation avec Firestore
- ✅ Toggle dans les paramètres

### Admin
- ✅ Panel d'administration
- ✅ Statistiques globales
- ✅ Modération (structure prête)

## 🏗️ Architecture

```
lib/
├── core/                           # Code partagé
│   ├── constants/                  # Constantes de l'app
│   ├── exceptions/                 # Gestion des erreurs
│   ├── router/                     # Navigation go_router
│   ├── services/                   # Services Firebase
│   ├── theme/                      # Thèmes et couleurs
│   ├── widgets/                    # Widgets réutilisables
│   ├── controllers/                # Controllers globaux
│   └── providers/                  # Providers Riverpod
├── features/                       # Features de l'app
│   ├── auth/                       # Authentification
│   │   ├── models/
│   │   ├── services/
│   │   ├── repositories/
│   │   ├── controllers/
│   │   └── presentation/
│   ├── posts/                      # Publications
│   ├── events/                     # Événements
│   ├── salons/                     # Salons de chat
│   ├── chat/                       # Messages privés
│   ├── profile/                    # Profil utilisateur
│   ├── admin/                      # Administration
│   └── home/                       # Écran d'accueil
└── main.dart                       # Point d'entrée
```

## 🚀 Installation

### Prérequis

- Flutter SDK 3.24 ou supérieur
- Dart SDK 3.4 ou supérieur
- Firebase CLI
- Un compte Firebase
- Android Studio / Xcode (pour les émulateurs)

### 1. Cloner le projet

```bash
git clone https://github.com/your-username/kora.git
cd kora
```

### 2. Installer les dépendances

```bash
flutter pub get
```

### 3. Configuration Firebase

#### a) Créer un projet Firebase

1. Allez sur [Firebase Console](https://console.firebase.google.com/)
2. Créez un nouveau projet
3. Activez les services suivants :
   - **Authentication** (Email/Password et Google)
   - **Cloud Firestore**
   - **Firebase Storage**
   - **Firebase Cloud Messaging**

#### b) Configuration Android

1. Dans Firebase Console, ajoutez une application Android
2. Téléchargez le fichier `google-services.json`
3. Placez-le dans `android/app/`

```bash
android/
└── app/
    └── google-services.json  ← Ici
```

4. Modifiez `android/app/build.gradle` :

```gradle
android {
    defaultConfig {
        minSdkVersion 21  // Minimum pour Firebase
    }
}
```

#### c) Configuration iOS

1. Dans Firebase Console, ajoutez une application iOS
2. Téléchargez le fichier `GoogleService-Info.plist`
3. Placez-le dans `ios/Runner/`

```bash
ios/
└── Runner/
    └── GoogleService-Info.plist  ← Ici
```

4. Modifiez `ios/Podfile` :

```ruby
platform :ios, '12.0'  # Minimum pour Firebase
```

5. Installez les pods :

```bash
cd ios
pod install
cd ..
```

#### d) Initialiser Firebase dans le code

Exécutez FlutterFire CLI (recommandé) :

```bash
# Installer FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurer Firebase
flutterfire configure
```

Cela générera automatiquement `lib/firebase_options.dart`.

**Ou** créez manuellement `lib/firebase_options.dart` avec vos configurations.

#### e) Configuration Firestore

1. Dans Firebase Console → Firestore Database
2. Créez une base de données en mode **Production**
3. Ajoutez ces règles de sécurité :

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Posts
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
                               request.auth.uid == resource.data.authorId;
    }
    
    // Comments
    match /comments/{commentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
                               request.auth.uid == resource.data.authorId;
    }
    
    // Events
    match /events/{eventId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
                               request.auth.uid == resource.data.organizerId;
    }
    
    // Salons
    match /salons/{salonId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
                       request.auth.uid in resource.data.adminIds;
    }
    
    // Conversations & Messages
    match /conversations/{conversationId} {
      allow read, write: if request.auth != null && 
                           request.auth.uid in resource.data.participantIds;
    }
    
    match /messages/{messageId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

#### f) Configuration Storage

1. Dans Firebase Console → Storage
2. Ajoutez ces règles de sécurité :

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                      request.resource.size < 5 * 1024 * 1024; // 5MB max
    }
  }
}
```

#### g) Configuration FCM (Notifications Push)

##### Android
1. Le fichier `google-services.json` contient déjà la config FCM
2. Pas d'étape supplémentaire nécessaire

##### iOS
1. Dans Firebase Console → Project Settings → Cloud Messaging
2. Uploadez votre **APNs Authentication Key** ou **APNs Certificate**
3. Configurez les capabilities dans Xcode :
   - Ouvrez `ios/Runner.xcworkspace`
   - Signing & Capabilities → + Capability
   - Ajoutez "Push Notifications" et "Background Modes"
   - Cochez "Remote notifications" dans Background Modes

### 4. Créer le fichier .env (optionnel)

Créez `.env` à la racine :

```env
APP_NAME=Kora
APP_VERSION=1.0.0
```

### 5. Ajouter les assets

Créez la structure des dossiers d'assets :

```bash
mkdir -p assets/images assets/icons assets/fonts
```

**Important** : Ajoutez une image pour Google Sign-In :
- Téléchargez le logo Google
- Placez-le dans `assets/images/google_logo.png`

Pour les polices Inter, téléchargez-les depuis [Google Fonts](https://fonts.google.com/specimen/Inter) et placez-les dans `assets/fonts/`.

### 6. Lancer l'application

```bash
# Développement
flutter run

# Release
flutter run --release
```

## 🧪 Tests

### Lancer les tests unitaires

```bash
flutter test
```

### Lancer les tests avec coverage

```bash
flutter test --coverage
```

### Tests inclus

- ✅ Tests unitaires pour AuthController
- ✅ Tests unitaires pour PostController
- ✅ Tests des modèles de données
- ✅ Tests des validators

## 🎨 Design

### Palette de couleurs

- **Primary** : #10B981 (Vert moderne)
- **Secondary** : #34D399 (Vert clair)
- **Background Light** : #FAFAFA
- **Background Dark** : #0F172A
- **Text Light** : #1F2937
- **Text Dark** : #F9FAFB

### Niveaux universitaires

- **L1** : Bleu (#3B82F6)
- **L2** : Violet (#A855F7)
- **L3** : Rose (#EC4899)

## 📦 Dépendances principales

```yaml
dependencies:
  flutter_riverpod: ^2.5.1        # State management
  go_router: ^14.2.0              # Navigation
  firebase_core: ^3.3.0           # Firebase core
  firebase_auth: ^5.1.4           # Authentication
  cloud_firestore: ^5.2.1         # Database
  firebase_storage: ^12.1.3       # File storage
  firebase_messaging: ^15.0.4     # Push notifications
  google_sign_in: ^6.2.1          # Google auth
  shared_preferences: ^2.2.3      # Local storage
  cached_network_image: ^3.3.1    # Image caching
  image_picker: ^1.1.2            # Image selection
  intl: ^0.19.0                   # Internationalization
  timeago: ^3.6.1                 # Relative time
```

## 📝 Configuration Firebase Cloud Messaging

### Tester les notifications

1. Obtenez le token FCM (visible dans les logs au démarrage)
2. Dans Firebase Console → Cloud Messaging → Send test message
3. Collez le token FCM
4. Envoyez la notification

### Notifications personnalisées

Le service FCM est configuré dans `lib/core/services/fcm_service.dart`.

Pour envoyer des notifications via code backend :

```javascript
// Exemple Node.js
const admin = require('firebase-admin');

admin.messaging().send({
  token: userFcmToken,
  notification: {
    title: 'Nouveau message',
    body: 'Vous avez reçu un nouveau message'
  },
  data: {
    type: 'message',
    conversationId: 'xxx'
  }
});
```

## 🔐 Sécurité

### Bonnes pratiques implémentées

- ✅ Authentification requise pour toutes les routes
- ✅ Validation côté client ET serveur (Firestore rules)
- ✅ Limitation de taille des fichiers (5MB)
- ✅ Sanitization des entrées utilisateur
- ✅ Protection contre les injections
- ✅ HTTPS uniquement

### Ce qui reste à faire (Production)

- ⚠️ Rate limiting sur les API calls
- ⚠️ Monitoring et logging avancé
- ⚠️ Backup automatique Firestore
- ⚠️ Tests de sécurité (pentesting)
- ⚠️ Conformité RGPD complète

## 🚀 Déploiement

### Android (Google Play)

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommandé)
flutter build appbundle --release
```

### iOS (App Store)

```bash
# Build iOS
flutter build ios --release

# Ouvrir dans Xcode
open ios/Runner.xcworkspace
```

Puis archivez et uploadez via Xcode.

## 🐛 Résolution de problèmes

### Erreur : "No Firebase App"

Vérifiez que `Firebase.initializeApp()` est appelé dans `main.dart` avant `runApp()`.

### Erreur : "MissingPluginException"

```bash
flutter clean
flutter pub get
```

### Erreur Google Sign-In iOS

Vérifiez que vous avez ajouté le `REVERSED_CLIENT_ID` dans `Info.plist`.

### Erreur FCM

- **Android** : Vérifiez `google-services.json`
- **iOS** : Vérifiez les capabilities et APNs

## 📚 Documentation

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Riverpod Documentation](https://riverpod.dev/)
- [Go Router Documentation](https://pub.dev/packages/go_router)

## 🤝 Contribution

Les contributions sont les bienvenues ! Veuillez créer une issue avant de soumettre une pull request.

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 👥 Auteurs

- **TOHOU Seth** - Développeur principal

## 🙏 Remerciements

- Flutter Team pour l'excellent framework
- Firebase Team pour les services backend
- La communauté open source

---

**Note** : Ceci est un MVP (Minimum Viable Product). Certaines fonctionnalités sont marquées comme "à venir" et peuvent être implémentées dans les versions futures.

Pour toute question ou support, ouvrez une issue sur GitHub.# kora_hensa
