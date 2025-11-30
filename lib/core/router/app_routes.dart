class AppRoutes {
  // Auth Routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  
  // Main Routes
  static const String home = '/home';
  static const String createPost = '/create-post';
  static const String postDetail = '/post/:postId';
  
  // Events Routes
  static const String events = '/events';
  static const String eventDetail = '/event/:eventId';
  static const String createEvent = '/create-event';
  
  // Salons Routes
  static const String salons = '/salons';
  static const String salonChat = '/salon/:salonId';
  
  // Conversations Routes
  static const String conversations = '/conversations';
  static const String chatView = '/chat/:conversationId';
  
  // Profile Routes
  static const String profile = '/profile/:userId';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  
  // Admin Routes
  static const String admin = '/admin';
  
  // Helper methods
  static String postDetailPath(String postId) => '/post/$postId';
  static String eventDetailPath(String eventId) => '/event/$eventId';
  static String salonChatPath(String salonId) => '/salon/$salonId';
  static String chatViewPath(String conversationId) => '/chat/$conversationId';
  static String profilePath(String userId) => '/profile/$userId';
}