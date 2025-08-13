// lib/features/auth/domain/repositories/auth_repository.dart

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../entities/auth_result.dart';
import '../entities/verification_result.dart';

abstract class AuthRepository {
  // Email & Password Authentication
  Future<Either<Failure, AuthResult>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, AuthResult>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  });

  // Phone Authentication
  Future<Either<Failure, VerificationResult>> verifyPhoneNumber({
    required String phoneNumber,
    Duration timeout = const Duration(seconds: 60),
  });

  Future<Either<Failure, AuthResult>> signInWithPhoneCredential({
    required String verificationId,
    required String smsCode,
  });

  // Password Reset
  Future<Either<Failure, void>> sendPasswordResetEmail({
    required String email,
  });

  Future<Either<Failure, void>> confirmPasswordReset({
    required String code,
    required String newPassword,
  });

  // Email Verification
  Future<Either<Failure, void>> sendEmailVerification();
  Future<Either<Failure, void>> reloadUser();

  // User Management
  Future<Either<Failure, void>> updateUserProfile({
    String? displayName,
    String? photoURL,
  });

  Future<Either<Failure, void>> updateUserStatus(UserStatus status);
  Future<Either<Failure, void>> updateLastSeen();

  // Session Management
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, User?>> getCurrentUser();
  Stream<User?> get authStateChanges;
  Stream<User?> get userChanges;

  // User Data Management
  Future<Either<Failure, void>> saveUserToFirestore(User user);
  Future<Either<Failure, User?>> getUserFromFirestore(String uid);
  Future<Either<Failure, void>> deleteUserAccount();

  // Account Linking
  Future<Either<Failure, AuthResult>> linkWithEmailCredential({
    required String email,
    required String password,
  });

  Future<Either<Failure, AuthResult>> linkWithPhoneCredential({
    required String verificationId,
    required String smsCode,
  });

  Future<Either<Failure, void>> unlinkProvider(String providerId);

  // Token Management
  Future<Either<Failure, String>> getIdToken({bool forceRefresh = false});
  Future<Either<Failure, void>> setCustomClaims(Map<String, dynamic> claims);
}