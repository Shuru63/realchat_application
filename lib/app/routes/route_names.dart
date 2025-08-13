/// Route Names
/// Contains all route name constants used throughout the application
class RouteNames {
  // Auth Routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String phoneAuth = '/phone-auth';
  static const String otpVerification = '/otp-verification';
  static const String forgotPassword = '/forgot-password';
  
  // Main App Routes
  static const String home = '/home';
  static const String chats = '/chats';
  static const String calls = '/calls';
  static const String contacts = '/contacts';
  static const String settings = '/settings';
  
  // Chat Routes
  static const String chatDetail = '/chat/:chatId';
  static const String newChat = '/new-chat';
  static const String newGroup = '/new-group';
  static const String groupSettings = '/group/:groupId/settings';
  static const String chatMedia = '/chat/:chatId/media';
  static const String chatSearch = '/chat/:chatId/search';
  
  // Call Routes
  static const String incomingCall = '/incoming-call';
  static const String outgoingCall = '/outgoing-call';
  static const String activeCall = '/active-call/:callId';
  static const String callHistory = '/call-history';
  
  // Contact Routes
  static const String contactDetail = '/contact/:contactId';
  static const String addContact = '/add-contact';
  static const String selectContacts = '/select-contacts';
  static const String blockedContacts = '/blocked-contacts';
  
  // Profile Routes
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String profilePhoto = '/profile-photo';
  
  // Settings Routes
  static const String accountSettings = '/settings/account';
  static const String privacySettings = '/settings/privacy';
  static const String notificationSettings = '/settings/notifications';
  static const String chatSettings = '/settings/chat';
  static const String callSettings = '/settings/call';
  static const String storageSettings = '/settings/storage';
  static const String securitySettings = '/settings/security';
  static const String helpSupport = '/settings/help';
  static const String aboutApp = '/settings/about';
  
  // Media Routes
  static const String cameraPreview = '/camera-preview';
  static const String imagePreview = '/image-preview';
  static const String videoPreview = '/video-preview';
  static const String documentPreview = '/document-preview';
  static const String mediaGallery = '/media-gallery';
  
  // Utility Routes
  static const String webView = '/webview';
  static const String mapView = '/map';
  static const String qrScanner = '/qr-scanner';
  static const String fileManager = '/file-manager';
  
  // Error Routes
  static const String notFound = '/404';
  static const String error = '/error';
  
  // Helper methods for parameterized routes
  
  /// Generate chat detail route with chat ID
  static String chatDetailRoute(String chatId) => '/chat/$chatId';
  
  /// Generate group settings route with group ID
  static String groupSettingsRoute(String groupId) => '/group/$groupId/settings';
  
  /// Generate chat media route with chat ID
  static String chatMediaRoute(String chatId) => '/chat/$chatId/media';
  
  /// Generate chat search route with chat ID
  static String chatSearchRoute(String chatId) => '/chat/$chatId/search';
  
  /// Generate active call route with call ID
  static String activeCallRoute(String callId) => '/active-call/$callId';
  
  /// Generate contact detail route with contact ID
  static String contactDetailRoute(String contactId) => '/contact/$contactId';
  
  /// Extract chat ID from chat detail route
  static String? extractChatId(String route) {
    final regex = RegExp(r'^/chat/([^/]+)$');
    final match = regex.firstMatch(route);
    return match?.group(1);
  }
  
  /// Extract group ID from group settings route
  static String? extractGroupId(String route) {
    final regex = RegExp(r'^/group/([^/]+)/settings$');
    final match = regex.firstMatch(route);
    return match?.group(1);
  }
  
  /// Extract call ID from active call route
  static String? extractCallId(String route) {
    final regex = RegExp(r'^/active-call/([^/]+)$');
    final match = regex.firstMatch(route);
    return match?.group(1);
  }
  
  /// Extract contact ID from contact detail route
  static String? extractContactId(String route) {
    final regex = RegExp(r'^/contact/([^/]+)$');
    final match = regex.firstMatch(route);
    return match?.group(1);
  }
  
  /// Check if route is auth related
  static bool isAuthRoute(String route) {
    return [
      splash,
      onboarding,
      login,
      register,
      phoneAuth,
      otpVerification,
      forgotPassword,
    ].contains(route);
  }
  
  /// Check if route requires authentication
  static bool requiresAuth(String route) {
    return !isAuthRoute(route) && route != notFound && route != error;
  }
  
  /// Get route display name for analytics
  static String getRouteDisplayName(String route) {
    switch (route) {
      case splash:
        return 'Splash';
      case onboarding:
        return 'Onboarding';
      case login:
        return 'Login';
      case register:
        return 'Register';
      case phoneAuth:
        return 'Phone Auth';
      case otpVerification:
        return 'OTP Verification';
      case forgotPassword:
        return 'Forgot Password';
      case home:
        return 'Home';
      case chats:
        return 'Chats';
      case calls:
        return 'Calls';
      case contacts:
        return 'Contacts';
      case settings:
        return 'Settings';
      case newChat:
        return 'New Chat';
      case newGroup:
        return 'New Group';
      case incomingCall:
        return 'Incoming Call';
      case outgoingCall:
        return 'Outgoing Call';
      case callHistory:
        return 'Call History';
      case addContact:
        return 'Add Contact';
      case selectContacts:
        return 'Select Contacts';
      case blockedContacts:
        return 'Blocked Contacts';
      case profile:
        return 'Profile';
      case editProfile:
        return 'Edit Profile';
      case profilePhoto:
        return 'Profile Photo';
      case accountSettings:
        return 'Account Settings';
      case privacySettings:
        return 'Privacy Settings';
      case notificationSettings:
        return 'Notification Settings';
      case chatSettings:
        return 'Chat Settings';
      case callSettings:
        return 'Call Settings';
      case storageSettings:
        return 'Storage Settings';
      case securitySettings:
        return 'Security Settings';
      case helpSupport:
        return 'Help & Support';
      case aboutApp:
        return 'About App';
      case cameraPreview:
        return 'Camera Preview';
      case imagePreview:
        return 'Image Preview';
      case videoPreview:
        return 'Video Preview';
      case documentPreview:
        return 'Document Preview';
      case mediaGallery:
        return 'Media Gallery';
      case webView:
        return 'Web View';
      case mapView:
        return 'Map View';
      case qrScanner:
        return 'QR Scanner';
      case fileManager:
        return 'File Manager';
      case notFound:
        return '404 Not Found';
      case error:
        return 'Error';
      default:
        // Handle parameterized routes
        if (route.startsWith('/chat/') && route.split('/').length == 3) {
          return 'Chat Detail';
        } else if (route.contains('/group/') && route.endsWith('/settings')) {
          return 'Group Settings';
        } else if (route.contains('/chat/') && route.endsWith('/media')) {
          return 'Chat Media';
        } else if (route.contains('/chat/') && route.endsWith('/search')) {
          return 'Chat Search';
        } else if (route.startsWith('/active-call/')) {
          return 'Active Call';
        } else if (route.startsWith('/contact/')) {
          return 'Contact Detail';
        }
        return 'Unknown';
    }
  }
  
  // Prevent instantiation
  const RouteNames._();
}