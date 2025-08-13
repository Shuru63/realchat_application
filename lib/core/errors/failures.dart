// lib/core/errors/failures.dart

abstract class Failure {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => message.hashCode ^ code.hashCode;

  @override
  String toString() => 'Failure(message: $message, code: $code)';
}

// Authentication Failures
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});

  factory AuthFailure.invalidCredentials() => const AuthFailure(
        message: 'Invalid email or password',
        code: 401,
      );

  factory AuthFailure.userNotFound() => const AuthFailure(
        message: 'User not found',
        code: 404,
      );

  factory AuthFailure.emailAlreadyInUse() => const AuthFailure(
        message: 'Email is already in use',
        code: 409,
      );

  factory AuthFailure.weakPassword() => const AuthFailure(
        message: 'Password is too weak',
        code: 400,
      );

  factory AuthFailure.tooManyRequests() => const AuthFailure(
        message: 'Too many requests. Please try again later',
        code: 429,
      );

  factory AuthFailure.otpInvalid() => const AuthFailure(
        message: 'Invalid OTP code',
        code: 400,
      );

  factory AuthFailure.phoneNumberInvalid() => const AuthFailure(
        message: 'Invalid phone number',
        code: 400,
      );
}

// Network Failures
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code});

  factory NetworkFailure.noInternet() => const NetworkFailure(
        message: 'No internet connection',
        code: 0,
      );

  factory NetworkFailure.timeout() => const NetworkFailure(
        message: 'Request timeout',
        code: 408,
      );

  factory NetworkFailure.serverError() => const NetworkFailure(
        message: 'Server error occurred',
        code: 500,
      );

  factory NetworkFailure.badRequest() => const NetworkFailure(
        message: 'Bad request',
        code: 400,
      );

  factory NetworkFailure.unauthorized() => const NetworkFailure(
        message: 'Unauthorized access',
        code: 401,
      );

  factory NetworkFailure.forbidden() => const NetworkFailure(
        message: 'Access forbidden',
        code: 403,
      );

  factory NetworkFailure.notFound() => const NetworkFailure(
        message: 'Resource not found',
        code: 404,
      );
}

// Chat Failures
class ChatFailure extends Failure {
  const ChatFailure({required super.message, super.code});

  factory ChatFailure.messageNotSent() => const ChatFailure(
        message: 'Failed to send message',
        code: 500,
      );

  factory ChatFailure.messageNotDelivered() => const ChatFailure(
        message: 'Message delivery failed',
        code: 502,
      );

  factory ChatFailure.chatNotFound() => const ChatFailure(
        message: 'Chat not found',
        code: 404,
      );

  factory ChatFailure.permissionDenied() => const ChatFailure(
        message: 'Permission denied',
        code: 403,
      );

  factory ChatFailure.mediaUploadFailed() => const ChatFailure(
        message: 'Failed to upload media',
        code: 500,
      );
}

// Call Failures
class CallFailure extends Failure {
  const CallFailure({required super.message, super.code});

  factory CallFailure.connectionFailed() => const CallFailure(
        message: 'Failed to establish call connection',
        code: 500,
      );

  factory CallFailure.callNotAnswered() => const CallFailure(
        message: 'Call was not answered',
        code: 408,
      );

  factory CallFailure.callDeclined() => const CallFailure(
        message: 'Call was declined',
        code: 410,
      );

  factory CallFailure.microphonePermissionDenied() => const CallFailure(
        message: 'Microphone permission denied',
        code: 403,
      );

  factory CallFailure.cameraPermissionDenied() => const CallFailure(
        message: 'Camera permission denied',
        code: 403,
      );

  factory CallFailure.zegoInitializationFailed() => const CallFailure(
        message: 'Failed to initialize Zego SDK',
        code: 500,
      );
}

// Storage Failures
class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code});

  factory StorageFailure.uploadFailed() => const StorageFailure(
        message: 'File upload failed',
        code: 500,
      );

  factory StorageFailure.downloadFailed() => const StorageFailure(
        message: 'File download failed',
        code: 500,
      );

  factory StorageFailure.fileNotFound() => const StorageFailure(
        message: 'File not found',
        code: 404,
      );

  factory StorageFailure.insufficientStorage() => const StorageFailure(
        message: 'Insufficient storage space',
        code: 507,
      );

  factory StorageFailure.fileSizeExceeded() => const StorageFailure(
        message: 'File size exceeds limit',
        code: 413,
      );
}

// Contact Failures
class ContactFailure extends Failure {
  const ContactFailure({required super.message, super.code});

  factory ContactFailure.contactNotFound() => const ContactFailure(
        message: 'Contact not found',
        code: 404,
      );

  factory ContactFailure.contactAlreadyExists() => const ContactFailure(
        message: 'Contact already exists',
        code: 409,
      );

  factory ContactFailure.permissionDenied() => const ContactFailure(
        message: 'Contact permission denied',
        code: 403,
      );

  factory ContactFailure.syncFailed() => const ContactFailure(
        message: 'Failed to sync contacts',
        code: 500,
      );
}