class AppConstants {
  // App Info
  static const String appName = 'Kora';
  static const String appVersion = '1.0.0';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String postsCollection = 'posts';
  static const String commentsCollection = 'comments';
  static const String eventsCollection = 'events';
  static const String salonsCollection = 'salons';
  static const String conversationsCollection = 'conversations';
  static const String messagesCollection = 'messages';
  static const String notificationsCollection = 'notifications';
  
  // Storage Paths
  static const String profilePicturesPath = 'profile_pictures';
  static const String postImagesPath = 'post_images';
  static const String eventImagesPath = 'event_images';
  static const String chatImagesPath = 'chat_images';
  
  // SharedPreferences Keys
  static const String themeKey = 'theme_mode';
  static const String onboardingKey = 'onboarding_completed';
  static const String languageKey = 'language';
  
  // Pagination
  static const int postsPerPage = 20;
  static const int commentsPerPage = 50;
  static const int messagesPerPage = 50;
  
  // University Levels
  static const List<String> universityLevels = ['L1', 'L2', 'L3'];
  
  // User Roles
  static const String roleStudent = 'student';
  static const String roleAdmin = 'admin';
  static const String roleModerator = 'moderator';
  
  // Limits
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxPostLength = 5000;
  static const int maxCommentLength = 1000;
  static const int maxBioLength = 200;
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration cacheTimeout = Duration(hours: 1);
}