// lib/features/auth/data/datasources/auth_remote_data_source.dart

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';
import '../models/auth_result_model.dart';
import '../models/verification_result_model.dart';
import '../../domain/entities/user.dart' as domain;

abstract class AuthRemoteDataSource {
  Future<AuthResultModel> signInWithEmailAndPassword(String email, String password);
  Future<AuthResultModel> signUpWithEmailAndPassword(String email, String password, String? displayName);
  Future<VerificationResultModel> verifyPhoneNumber(String phoneNumber, Duration timeout);
  Future<AuthResultModel> signInWithPhoneCredential(String verificationId, String smsCode);
  Future<void> sendPasswordResetEmail(String email);
  Future<void> sendEmailVerification();
  Future<void> updateUserProfile(String? displayName, String? photoURL);
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Stream<UserModel?> get authStateChanges;
  Future<void> saveUserToFirestore(UserModel user);
  Future<UserModel?> getUserFromFirestore(String uid);
  Future<void> updateUserStatus(String uid, domain.UserStatus status);
  Future<void> updateLastSeen(String uid);
  Future<String> getIdToken(bool forceRefresh);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl({
    required firebase_auth.FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  }) : _firebaseAuth = firebaseAuth, _firestore = firestore;

  @override
  Future<AuthResultModel> signInWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthResultModel.fromFirebaseAuthResult(credential);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      throw AuthException(message: 'Sign in failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthResultModel> signUpWithEmailAndPassword(
    String email, 
    String password, 
    String? displayName,
  ) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name if provided
      if (displayName != null && credential.user != null) {
        await credential.user!.updateDisplayName(displayName);
      }

      final authResult = AuthResultModel.fromFirebaseAuthResult(credential);
      
      // Save user to Firestore
      if (authResult.user != null) {
        final userModel = UserModel.fromEntity(authResult.user!);
        await saveUserToFirestore(userModel);
      }

      return authResult;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      throw AuthException(message: 'Sign up failed: ${e.toString()}');
    }
  }

  @override
  Future<VerificationResultModel> verifyPhoneNumber(String phoneNumber, Duration timeout) async {
    try {
      String? verificationId;
      String? smsCode;
      bool isAutoRetrieved = false;

      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: timeout,
        verificationCompleted: (firebase_auth.PhoneAuthCredential credential) {
          smsCode = credential.smsCode;
          isAutoRetrieved = true;
        },
        verificationFailed: (firebase_auth.FirebaseAuthException e) {
          throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
        },
        codeSent: (String verId, int? resendToken) {
          verificationId = verId;
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId = verId;
        },
      );

      // Wait for verification ID to be set
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (verificationId == null) {
        throw const AuthException(message: 'Failed to get verification ID');
      }

      return VerificationResultModel(
        verificationId: verificationId!,
        smsCode: smsCode,
        isAutoRetrieved: isAutoRetrieved,
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: 'Phone verification failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthResultModel> signInWithPhoneCredential(String verificationId, String smsCode) async {
    try {
      final credential = firebase_auth.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final authResult = AuthResultModel.fromFirebaseAuthResult(userCredential);

      // Save user to Firestore if new user
      if (authResult.isNewUser && authResult.user != null) {
        final userModel = UserModel.fromEntity(authResult.user!);
        await saveUserToFirestore(userModel);
      }

      return authResult;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      throw AuthException(message: 'Phone sign in failed: ${e.toString()}');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      throw AuthException(message: 'Failed to send password reset email: ${e.toString()}');
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'No user signed in');
      }
      await user.sendEmailVerification();
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      throw AuthException(message: 'Failed to send email verification: ${e.toString()}');
    }
  }

  @override
  Future<void> updateUserProfile(String? displayName, String? photoURL) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'No user signed in');
      }

      await user.updateDisplayName(displayName);
      await user.updatePhotoURL(photoURL);
      
      // Update in Firestore as well
      await _firestore.collection('users').doc(user.uid).update({
        if (displayName != null) 'displayName': displayName,
        if (photoURL != null) 'photoURL': photoURL,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      throw AuthException(message: 'Failed to update profile: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        // Update user status to offline before signing out
        await updateUserStatus(user.uid, domain.UserStatus.offline);
      }
      await _firebaseAuth.signOut();
    } catch (e) {
      throw AuthException(message: 'Sign out failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) return null;

      // Get additional user data from Firestore
      final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      
      if (userDoc.exists) {
        return UserModel.fromJson(userDoc.data()!);
      } else {
        // Create user model from Firebase Auth user
        final userModel = UserModel.fromFirebaseUser(firebaseUser);
        await saveUserToFirestore(userModel);
        return userModel;
      }
    } catch (e) {
      throw AuthException(message: 'Failed to get current user: ${e.toString()}');
    }
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      
      try {
        final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        if (userDoc.exists) {
          return UserModel.fromJson(userDoc.data()!);
        } else {
          final userModel = UserModel.fromFirebaseUser(firebaseUser);
          await saveUserToFirestore(userModel);
          return userModel;
        }
      } catch (e) {
        return UserModel.fromFirebaseUser(firebaseUser);
      }
    });
  }

  @override
  Future<void> saveUserToFirestore(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(user.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      throw StorageException('Failed to save user to Firestore: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getUserFromFirestore(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        return UserModel.fromJson(userDoc.data()!);
      }
      return null;
    } catch (e) {
      throw StorageException('Failed to get user from Firestore: ${e.toString()}');
    }
  }

  @override
  Future<void> updateUserStatus(String uid, domain.UserStatus status) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw StorageException('Failed to update user status: ${e.toString()}');
    }
  }

  @override
  Future<void> updateLastSeen(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastSeen': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw StorageException('Failed to update last seen: ${e.toString()}');
    }
  }

  @override
  Future<String> getIdToken(bool forceRefresh) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'No user signed in');
      }
      return await user.getIdToken(forceRefresh);
    } catch (e) {
      throw AuthException(message: 'Failed to get ID token: ${e.toString()}');
    }
  }

  String _mapFirebaseAuthError(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'invalid-verification-code':
        return 'The verification code is invalid.';
      case 'invalid-verification-id':
        return 'The verification ID is invalid.';
      case 'quota-exceeded':
        return 'SMS quota exceeded.';
      default:
        return e.message ?? 'An unknown error occurred.';
    }
  }
}