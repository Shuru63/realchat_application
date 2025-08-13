// lib/features/auth/domain/entities/user.dart

import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String uid;
  final String? email;
  final String? phoneNumber;
  final String? displayName;
  final String? photoURL;
  final bool emailVerified;
  final DateTime? createdAt;
  final DateTime? lastSeen;
  final UserStatus status;
  final Map<String, dynamic>? metadata;

  const User({
    required this.uid,
    this.email,
    this.phoneNumber,
    this.displayName,
    this.photoURL,
    this.emailVerified = false,
    this.createdAt,
    this.lastSeen,
    this.status = UserStatus.offline,
    this.metadata,
  });

  User copyWith({
    String? uid,
    String? email,
    String? phoneNumber,
    String? displayName,
    String? photoURL,
    bool? emailVerified,
    DateTime? createdAt,
    DateTime? lastSeen,
    UserStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        email,
        phoneNumber,
        displayName,
        photoURL,
        emailVerified,
        createdAt,
        lastSeen,
        status,
        metadata,
      ];

  @override
  String toString() {
    return 'User('
        'uid: $uid, '
        'email: $email, '
        'phoneNumber: $phoneNumber, '
        'displayName: $displayName, '
        'status: $status'
        ')';
  }
}

enum UserStatus {
  online,
  offline,
  away,
  busy,
}