import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/error_widget.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/phone_auth_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/chat/presentation/pages/chats_page.dart';
import '../../features/chat/presentation/pages/chat_detail_page.dart';
import '../../features/call/presentation/pages/calls_page.dart';
import '../../features/call/presentation/pages/active_call_page.dart';
import '../../features/call/presentation/pages/incoming_call_page.dart';
import '../../features/call/presentation/pages/outgoing_call_page.dart';
import '../../features/contacts/presentation/pages/contacts_page.dart';
import '../../features/contacts/presentation/pages/contact_detail_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/profile_page.dart';
import '../../features/settings/presentation/pages/account_settings_page.dart';
import '../../features/settings/presentation/pages/privacy_settings_page.dart';
import '../../features/settings/presentation/pages/notification_settings_page.dart';
import 'route_names.dart';

/// App Router Provider
/// Manages navigation and routing throughout the application
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  
  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true,
    
    // Redirect logic based on authentication state
    redirect: (context, state) {
      final isAuthenticated = authState.when(
        data: (user) => user != null,
        loading: () => false,
        error: (_, __) => false,
      );
      
      final isAuthRoute = RouteNames.isAuthRoute(state.location);
      final isInitializing = authState.isLoading;
      
      // Show splash while initializing
      if (isInitializing && state.location != RouteNames.splash) {
        return RouteNames.splash;
      }
      
      // Redirect to login if not authenticated and not on auth route
      if (!isAuthenticated && !isAuthRoute && !isInitializing) {
        return RouteNames.login;
      }
      
      // Redirect to home if authenticated and on auth route
      if (isAuthenticated && isAuthRoute) {
        return RouteNames.home;
      }
      
      return null; // No redirect needed
    },
    
    // Error handling
    errorBuilder: (context, state) => Scaffold(
      body: CustomErrorWidget(
        type: ErrorType.notFound,
        title: 'Page Not Found',
        message: 'The page you\'re looking for doesn\'t exist.',
        buttonText: 'Go Home',
        onRetry: () => context.go(RouteNames.home),
      ),
    ),
    
    routes: [
      // Splash Route
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      
      // Authentication Routes
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      
      GoRoute(
        path: RouteNames.phoneAuth,
        name: 'phoneAuth',
        builder: (context, state) => const PhoneAuthPage(),
      ),
      
      GoRoute(
        path: RouteNames.otpVerification,
        name: 'otpVerification',
        builder: (context, state) {
          final phoneNumber = state.queryParameters['phone'] ?? '';
          final verificationId = state.queryParameters['verificationId'] ?? '';
          return OtpVerificationPage(
            phoneNumber: phoneNumber,
            verificationId: verificationId,
          );
        },
      ),
      
      // Main App Routes with Shell
      ShellRoute(
        builder: (context, state, child) => MainNavigationShell(child: child),
        routes: [
          // Home/Chats Route
          GoRoute(
            path: RouteNames.home,
            name: 'home',
            builder: (context, state) => const ChatsPage(),
          ),
          
          // Chats Routes
          GoRoute(
            path: RouteNames.chats,
            name: 'chats',
            builder: (context, state) => const ChatsPage(),
            routes: [
              GoRoute(
                path: 'detail/:chatId',
                name: 'chatDetail',
                builder: (context, state) {
                  final chatId = state.pathParameters['chatId']!;
                  return ChatDetailPage(chatId: chatId);
                },
              ),
            ],
          ),
          
          // Calls Routes
          GoRoute(
            path: RouteNames.calls,
            name: 'calls',
            builder: (context, state) => const CallsPage(),
            routes: [
              GoRoute(
                path: 'active/:callId',
                name: 'activeCall',
                builder: (context, state) {
                  final callId = state.pathParameters['callId']!;
                  return ActiveCallPage(callId: callId);
                },
              ),
            ],
          ),
          
          // Contacts Routes
          GoRoute(
            path: RouteNames.contacts,
            name: 'contacts',
            builder: (context, state) => const ContactsPage(),
            routes: [
              GoRoute(
                path: 'detail/:contactId',
                name: 'contactDetail',
                builder: (context, state) {
                  final contactId = state.pathParameters['contactId']!;
                  return ContactDetailPage(contactId: contactId);
                },
              ),
            ],
          ),
          
          // Settings Routes
          GoRoute(
            path: RouteNames.settings,
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
            routes: [
              GoRoute(
                path: 'profile',
                name: 'profile',
                builder: (context, state) => const ProfilePage(),
              ),
              GoRoute(
                path: 'account',
                name: 'accountSettings',
                builder: (context, state) => const AccountSettingsPage(),
              ),
              GoRoute(
                path: 'privacy',
                name: 'privacySettings',
                builder: (context, state) => const PrivacySettingsPage(),
              ),
              GoRoute(
                path: 'notifications',
                name: 'notificationSettings',
                builder: (context, state) => const NotificationSettingsPage(),
              ),
            ],
          ),
        ],
      ),
      
      // Full-screen Routes (outside shell)
      GoRoute(
        path: RouteNames.incomingCall,
        name: 'incomingCall',
        builder: (context, state) {
          final callId = state.queryParameters['callId'] ?? '';
          final callerId = state.queryParameters['callerId'] ?? '';
          return IncomingCallPage(
            callId: callId,
            callerId: callerId,
          );
        },
      ),
      
      GoRoute(
        path: RouteNames.outgoingCall,
        name: 'outgoingCall',
        builder: (context, state) {
          final contactId = state.queryParameters['contactId'] ?? '';
          final isVideoCall = state.queryParameters['video'] == 'true';
          return OutgoingCallPage(
            contactId: contactId,
            isVideoCall: isVideoCall,
          );
        },
      ),
    ],
  );
});

/// Main Navigation Shell
/// Provides bottom navigation bar for main app sections
class MainNavigationShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainNavigationShell({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  int _getCurrentIndex(String location) {
    if (location.startsWith(RouteNames.chats) || location == RouteNames.home) {
      return 0;
    } else if (location.startsWith(RouteNames.calls)) {
      return 1;
    } else if (location.startsWith(RouteNames.contacts)) {
      return 2;
    } else if (location.startsWith(RouteNames.settings)) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouter.of(context).location;
    final currentIndex = _getCurrentIndex(location);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go(RouteNames.chats);
              break;
            case 1:
              context.go(RouteNames.calls);
              break;
            case 2:
              context.go(RouteNames.contacts);
              break;
            case 3:
              context.go(RouteNames.settings);
              break;
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.call_outlined),
            activeIcon: Icon(Icons.call),
            label: 'Calls',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.contacts_outlined),
            activeIcon: Icon(Icons.contacts),
            label: 'Contacts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// Route Names Constants
/// Centralized route path definitions
class RouteNames {
  // Auth routes
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String phoneAuth = '/phone-auth';
  static const String otpVerification = '/otp-verification';
  
  // Main routes
  static const String home = '/home';
  static const String chats = '/chats';
  static const String calls = '/calls';
  static const String contacts = '/contacts';
  static const String settings = '/settings';
  
  // Call routes
  static const String incomingCall = '/incoming-call';
  static const String outgoingCall = '/outgoing-call';
  
  // Auth route checker
  static bool isAuthRoute(String location) {
    return [
      splash,
      login,
      register,
      phoneAuth,
      otpVerification,
    ].contains(location) || location.startsWith(otpVerification);
  }
  
  // Navigation helper methods
  static String chatDetail(String chatId) => '$chats/detail/$chatId';
  static String contactDetail(String contactId) => '$contacts/detail/$contactId';
  static String activeCall(String callId) => '$calls/active/$callId';
  
  // Settings sub-routes
  static const String profile = '$settings/profile';
  static const String accountSettings = '$settings/account';
  static const String privacySettings = '$settings/privacy';
  static const String notificationSettings = '$settings/notifications';
  
  // Query parameter builders
  static String otpVerificationWithParams(String phone, String verificationId) {
    return '$otpVerification?phone=$phone&verificationId=$verificationId';
  }
  
  static String incomingCallWithParams(String callId, String callerId) {
    return '$incomingCall?callId=$callId&callerId=$callerId';
  }
  
  static String outgoingCallWithParams(String contactId, {bool isVideoCall = false}) {
    return '$outgoingCall?contactId=$contactId&video=$isVideoCall';
  }
}