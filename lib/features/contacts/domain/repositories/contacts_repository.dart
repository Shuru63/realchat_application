// lib/features/contacts/domain/repositories/contact_repository.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/contact_entity.dart';

abstract class ContactRepository {
  /// Get all contacts for the current user
  Future<Either<Failure, List<ContactEntity>>> getContacts();
  
  /// Search contacts by name or phone number
  Future<Either<Failure, List<ContactEntity>>> searchContacts(String query);
  
  /// Add a new contact
  Future<Either<Failure, void>> addContact(ContactEntity contact);
  
  /// Update existing contact
  Future<Either<Failure, void>> updateContact(ContactEntity contact);
  
  /// Delete a contact
  Future<Either<Failure, void>> deleteContact(String contactId);
  
  /// Get contact by ID
  Future<Either<Failure, ContactEntity>> getContactById(String contactId);
  
  /// Get contact by phone number
  Future<Either<Failure, ContactEntity?>> getContactByPhoneNumber(String phoneNumber);
  
  /// Sync contacts from device
  Future<Either<Failure, List<ContactEntity>>> syncDeviceContacts();
  
  /// Listen to contact status changes (online/offline)
  Stream<Either<Failure, List<ContactEntity>>> watchContactsStatus();
}