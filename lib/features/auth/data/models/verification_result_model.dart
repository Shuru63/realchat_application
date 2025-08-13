/ lib/features/auth/data/models/verification_result_model.dart

import '../../domain/entities/verification_result.dart';

class VerificationResultModel extends VerificationResult {
  const VerificationResultModel({
    required super.verificationId,
    super.smsCode,
    super.isAutoRetrieved,
  });

  factory VerificationResultModel.fromJson(Map<String, dynamic> json) {
    return VerificationResultModel(
      verificationId: json['verificationId'] as String,
      smsCode: json['smsCode'] as String?,
      isAutoRetrieved: json['isAutoRetrieved'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'verificationId': verificationId,
      'smsCode': smsCode,
      'isAutoRetrieved': isAutoRetrieved,
    };
  }
}