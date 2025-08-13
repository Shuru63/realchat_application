import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../domain/entities/auth_result.dart';
import 'user_model.dart';

class AuthResultModel extends AuthResult {
  const AuthResultModel({
    super.user,
    super.isNewUser,
    super.additionalUserInfo,
  });

  factory AuthResultModel.fromFirebaseAuthResult(
    firebase_auth.UserCredential credential,
  ) {
    return AuthResultModel(
      user: credential.user != null
          ? UserModel.fromFirebaseUser(credential.user!)
          : null,
      isNewUser: credential.additionalUserInfo?.isNewUser ?? false,
      additionalUserInfo: credential.additionalUserInfo?.username,
    );
  }
}