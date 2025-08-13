// lib/features/contacts/data/repositories/contact_repository_impl.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_remote_datasource.dart';
import '../models/contact_model.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ContactRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ContactEntity>>> getContacts() async {
    if (await networkInfo.isConnected) {
      try {
        final contacts = await remoteDataSource.getContacts();
        return Right(contacts);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<ContactEntity>>> searchContacts(String query) async {
    if (await networkInfo.isConnected) {
      try {
        final contacts = await remoteDataSource.searchContacts(query);
        return Right(contacts);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> addContact(ContactEntity contact) async {
    if (await networkInfo.isConnected) {
      try {
        final contactModel = ContactModel.fromEntity(contact);
        await remoteDataSource.addContact(contactModel);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> updateContact(ContactEntity contact) async {
    if (await networkInfo.isConnected) {
      try {
        final contactModel = ContactModel.fromEntity(contact);
        await remoteDataSource.updateContact(contactModel);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteContact(String contactId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteContact(contactId);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ContactEntity>> getContactById(String contactId) async {
    if (await networkInfo.isConnected) {
      try {
        final contact = await remoteDataSource.getContactById(contactId);
        return Right(contact);
      } on NotFoundException catch (e) {
        return Left(NotFoundFailure(message: e.message));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ContactEntity?>> getContactByPhoneNumber(String phoneNumber) async {
    if (await networkInfo.isConnected) {
      try {
        final contact = await remoteDataSource.getContactByPhoneNumber(phoneNumber);
        return Right(contact);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<ContactEntity>>> syncDeviceContacts() async {
    if (await networkInfo.isConnected) {
      try {
        final contacts = await remoteDataSource.syncDeviceContacts();
        return Right(contacts);
      } on PermissionDeniedException catch (e) {
        return Left(PermissionFailure(message: e.message));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on UnauthenticatedException catch (e) {
        return Left(AuthenticationFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Stream<Either<Failure, List<ContactEntity>>> watchContactsStatus() async* {
    try {
      yield* remoteDataSource.watchContactsStatus().map(
        (contacts) => Right<Failure, List<ContactEntity>>(contacts),
      );
    } on ServerException catch (e) {
      yield Left(ServerFailure(message: e.message));
    } on UnauthenticatedException catch (e) {
      yield Left(AuthenticationFailure(message: e.message));
    } catch (e) {
      yield Left(ServerFailure(message: 'Unknown error: $e'));
    }
  }
}