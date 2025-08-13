// lib/features/auth/presentation/providers/auth_state_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/verification_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_up_with_email.dart';
import '../../domain/usecases/verify_phone_number.dart';
import '../../domain/usecases/sign_in_with_phone.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/update_user_profile.dart';
import '../../domain/usecases/send_password_reset_email.dart';

// Auth State
abstract class AuthState extends Equatable {
  const AuthState();
}

class AuthInitial extends AuthState {
  @override
  List<Object> get props => [];
}

class AuthLoading extends AuthState {
  final String? message;
  
  const AuthLoading({this.message});
  
  @override
  List<Object?> get props => [message];
}

class AuthAuthenticated extends AuthState {
  final User user;
  
  const AuthAuthenticated({required this.user});
  
  @override
  List<Object> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  @override
  List<Object> get props => [];
}

class AuthError extends AuthState {
  final String message;
  final int? errorCode;
  
  const AuthError({required this.message, this.errorCode});
  
  @override
  List<Object?> get props => [message, errorCode];
}

class AuthPhoneVerificationSent extends AuthState {
  final VerificationResult verificationResult;
  
  const AuthPhoneVerificationSent({required this.verificationResult});
  
  @override
  List<Object> get props => [verificationResult];
}

class AuthPasswordResetSent extends AuthState {
  final String email;
  
  const AuthPasswordResetSent({required this.email});
  
  @override
  List<Object> get props => [email];
}

class AuthProfileUpdated extends AuthState {
  final User user;
  
  const AuthProfileUpdated({required this.user});
  
  @override
  List<Object> get props => [user];
}

// Auth State Notifier
class AuthStateNotifier extends StateNotifier<AuthState> {
  final SignInWithEmailUseCase _signInWithEmailUseCase;
  final SignUpWithEmailUseCase _signUpWithEmailUseCase;
  final VerifyPhoneNumberUseCase _verifyPhoneNumberUseCase;
  final SignInWithPhoneUseCase _signInWithPhoneUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final SignOutUseCase _signOutUseCase;
  final UpdateUserProfileUseCase _updateUserProfileUseCase;
  final SendPasswordResetEmailUseCase _sendPasswordResetEmailUseCase;
  final AuthRepository _authRepository;

  AuthStateNotifier({
    required SignInWithEmailUseCase signInWithEmailUseCase,
    required SignUpWithEmailUseCase signUpWithEmailUseCase,
    required VerifyPhoneNumberUseCase verifyPhoneNumberUseCase,
    required SignInWithPhoneUseCase signInWithPhoneUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required SignOutUseCase signOutUseCase,
    required UpdateUserProfileUseCase updateUserProfileUseCase,
    required SendPasswordResetEmailUseCase sendPasswordResetEmailUseCase,
    required AuthRepository authRepository,
  }) : _signInWithEmailUseCase = signInWithEmailUseCase,
       _signUpWithEmailUseCase = signUpWithEmailUseCase,
       _verifyPhoneNumberUseCase = verifyPhoneNumberUseCase,
       _signInWithPhoneUseCase = signInWithPhoneUseCase,
       _getCurrentUserUseCase = getCurrentUserUseCase,
       _signOutUseCase = signOutUseCase,
       _updateUserProfileUseCase = updateUserProfileUseCase,
       _sendPasswordResetEmailUseCase = sendPasswordResetEmailUseCase,
       _authRepository = authRepository,
       super(AuthInitial()) {
    _checkAuthStatus();
    _listenToAuthChanges();
  }

  // Check initial auth status
  Future<void> _checkAuthStatus() async {
    state = const AuthLoading(message: 'Checking authentication status...');
    
    final result = await _getCurrentUserUseCase();
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (user) {
        if (user != null) {
          state = AuthAuthenticated(user: user);
        } else {
          state = AuthUnauthenticated();
        }
      },
    );
  }

  // Listen to auth state changes
  void _listenToAuthChanges() {
    _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        state = AuthAuthenticated(user: user);
      } else {
        state = AuthUnauthenticated();
      }
    });
  }

  // Email & Password Sign In
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthLoading(message: 'Signing in...');
    
    final params = SignInParams(email: email, password: password);
    final result = await _signInWithEmailUseCase(params);
    
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (authResult) {
        if (authResult.user != null) {
          state = AuthAuthenticated(user: authResult.user!);
        } else {
          state = const AuthError(message: 'Sign in failed: No user returned');
        }
      },
    );
  }

  // Email & Password Sign Up
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AuthLoading(message: 'Creating account...');
    
    final params = SignUpParams(
      email: email, 
      password: password, 
      displayName: displayName,
    );
    final result = await _signUpWithEmailUseCase(params);
    
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (authResult) {
        if (authResult.user != null) {
          state = AuthAuthenticated(user: authResult.user!);
        } else {
          state = const AuthError(message: 'Sign up failed: No user returned');
        }
      },
    );
  }

  // Phone Number Verification
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    state = const AuthLoading(message: 'Sending verification code...');
    
    final params = PhoneVerifyParams(phoneNumber: phoneNumber, timeout: timeout);
    final result = await _verifyPhoneNumberUseCase(params);
    
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (verificationResult) {
        state = AuthPhoneVerificationSent(verificationResult: verificationResult);
        
        // If SMS code was auto-retrieved, automatically sign in
        if (verificationResult.isAutoRetrieved && verificationResult.smsCode != null) {
          signInWithPhone(
            verificationId: verificationResult.verificationId,
            smsCode: verificationResult.smsCode!,
          );
        }
      },
    );
  }

  // Phone Sign In
  Future<void> signInWithPhone({
    required String verificationId,
    required String smsCode,
  }) async {
    state = const AuthLoading(message: 'Verifying code...');
    
    final params = PhoneSignInParams(verificationId: verificationId, smsCode: smsCode);
    final result = await _signInWithPhoneUseCase(params);
    
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (authResult) {
        if (authResult.user != null) {
          state = AuthAuthenticated(user: authResult.user!);
        } else {
          state = const AuthError(message: 'Phone sign in failed: No user returned');
        }
      },
    );
  }

  // Send Password Reset Email
  Future<void> sendPasswordResetEmail({required String email}) async {
    state = const AuthLoading(message: 'Sending password reset email...');
    
    final result = await _sendPasswordResetEmailUseCase(email);
    
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (_) => state = AuthPasswordResetSent(email: email),
    );
  }

  // Update User Profile
  Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
  }) async {
    if (state is! AuthAuthenticated) {
      state = const AuthError(message: 'No user signed in');
      return;
    }

    state = const AuthLoading(message: 'Updating profile...');
    
    final params = UpdateProfileParams(
      displayName: displayName,
      photoURL: photoURL,
    );
    final result = await _updateUserProfileUseCase(params);
    
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (_) async {
        // Get updated user
        final userResult = await _getCurrentUserUseCase();
        userResult.fold(
          (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
          (user) {
            if (user != null) {
              state = AuthProfileUpdated(user: user);
            }
          },
        );
      },
    );
  }

  // Update User Status
  Future<void> updateUserStatus(UserStatus status) async {
    if (state is! AuthAuthenticated) return;

    final result = await _authRepository.updateUserStatus(status);
    result.fold(
      (failure) {
        // Log error but don't change state for status updates
        print('Failed to update user status: ${failure.message}');
      },
      (_) {
        // Status updated successfully
      },
    );
  }

  // Update Last Seen
  Future<void> updateLastSeen() async {
    if (state is! AuthAuthenticated) return;

    final result = await _authRepository.updateLastSeen();
    result.fold(
      (failure) {
        // Log error but don't change state
        print('Failed to update last seen: ${failure.message}');
      },
      (_) {
        // Last seen updated successfully
      },
    );
  }

  // Sign Out
  Future<void> signOut() async {
    state = const AuthLoading(message: 'Signing out...');
    
    final result = await _signOutUseCase();
    
    result.fold(
      (failure) => state = AuthError(message: failure.message, errorCode: failure.code),
      (_) => state = AuthUnauthenticated(),
    );
  }

  // Reset State
  void resetState() {
    state = AuthInitial();
  }

  // Clear Error
  void clearError() {
    if (state is AuthError) {
      state = AuthInitial();
    }
  }
}