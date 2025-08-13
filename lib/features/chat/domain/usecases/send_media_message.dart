// lib/features/chat/domain/usecases/send_media_message.dart

import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class SendMediaMessage implements UseCase<MessageEntity, SendMediaMessageParams> {
  final ChatRepository repository;

  SendMediaMessage(this.repository);

  @override
  Future<Either<Failure, MessageEntity>> call(SendMediaMessageParams params) async {
    return await repository.sendMediaMessage(
      params.chatId,
      params.senderId,
      params.receiverId,
      params.mediaFile,
      params.messageType,
      caption: params.caption,
      replyToMessageId: params.replyToMessageId,
    );
  }
}

class SendMediaMessageParams {
  final String chatId;
  final String senderId;
  final String receiverId;
  final File mediaFile;
  final MessageType messageType;
  final String? caption;
  final String? replyToMessageId;

  SendMediaMessageParams({
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.mediaFile,
    required this.messageType,
    this.caption,
    this.replyToMessageId,
  });
}
