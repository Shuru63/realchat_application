// lib/features/contacts/domain/usecases/get_contacts.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/contact_entity.dart';
import '../repositories/contact_repository.dart';

class GetContacts implements UseCase<List<ContactEntity>, NoParams> {
  final ContactRepository repository;

  GetContacts(this.repository);

  @override
  Future<Either<Failure, List<ContactEntity>>> call(NoParams params) async {
    return await repository.getContacts();
  }
}

// lib/features/contacts/domain/usecases/search_contacts.dart

class SearchContacts implements UseCase<List<ContactEntity>, String> {
  final ContactRepository repository;

  SearchContacts(this.repository);

  @override
  Future<Either<Failure, List<ContactEntity>>> call(String query) async {
    return await repository.searchContacts(query);
  }
}

// lib/features/contacts/domain/usecases/add_contact.dart

class AddContact implements UseCase<void, ContactEntity> {
  final ContactRepository repository;

  AddContact(this.repository);

  @override
  Future<Either<Failure, void>> call(ContactEntity contact) async {
    return await repository.addContact(contact);
  }
}

// lib/features/contacts/domain/usecases/sync_device_contacts.dart

class SyncDeviceContacts implements UseCase<List<ContactEntity>, NoParams> {
  final ContactRepository repository;

  SyncDeviceContacts(this.repository);

  @override
  Future<Either<Failure, List<ContactEntity>>> call(NoParams params) async {
    return await repository.syncDeviceContacts();
  }
}

// lib/features/contacts/domain/usecases/get_contact_by_phone.dart

class GetContactByPhoneNumber implements UseCase<ContactEntity?, String> {
  final ContactRepository repository;

  GetContactByPhoneNumber(this.repository);

  @override
  Future<Either<Failure, ContactEntity?>> call(String phoneNumber) async {
    return await repository.getContactByPhoneNumber(phoneNumber);
  }
}