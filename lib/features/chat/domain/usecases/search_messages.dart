// lib/features/chat/domain/usecases/search_messages.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class SearchMessages implements UseCase<List<MessageEntity>, SearchMessagesParams> {
  final ChatRepository repository;

  SearchMessages(this.repository);

  @override
  Future<Either<Failure, List<MessageEntity>>> call(SearchMessagesParams params) async {
    return await repository.searchMessages(params.chatId, params.query);
  }
}

class SearchMessagesParams {
  final String chatId;
  final String query;

  SearchMessagesParams({
    required this.chatId,
    required this.query,
  });
}