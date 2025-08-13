// lib/features/contacts/data/datasources/contact_remote_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:contacts_service/contacts_service.dart' as device_contacts;
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/error/exceptions.dart';
import '../models/contact_model.dart';

abstract class ContactRemoteDataSource {
  Future<List<ContactModel>> getContacts();
  Future<List<ContactModel>> searchContacts(String query);
  Future<void> addContact(ContactModel contact);
  Future<void> updateContact(ContactModel contact);
  Future<void> deleteContact(String contactId);
  Future<ContactModel> getContactById(String contactId);
  Future<ContactModel?> getContactByPhoneNumber(String phoneNumber);
  Future<List<ContactModel>> syncDeviceContacts();
  Stream<List<ContactModel>> watchContactsStatus();
}

class ContactRemoteDataSourceImpl implements ContactRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  ContactRemoteDataSourceImpl({
    required this.firestore,
    required this.firebaseAuth,
  });

  String get _currentUserId {
    final user = firebaseAuth.currentUser;
    if (user == null) throw UnauthenticatedException();
    return user.uid;
  }

  CollectionReference get _contactsCollection =>
      firestore.collection('users').doc(_currentUserId).collection('contacts');

  @override
  Future<List<ContactModel>> getContacts() async {
    try {
      final querySnapshot = await _contactsCollection
          .orderBy('name')
          .get();

      return querySnapshot.docs
          .map((doc) => ContactModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to get contacts: $e');
    }
  }

  @override
  Future<List<ContactModel>> searchContacts(String query) async {
    try {
      final querySnapshot = await _contactsCollection
          .where('name', isGreaterThanOrEqualTo: query.toLowerCase())
          .where('name', isLessThan: query.toLowerCase() + 'z')
          .get();

      final phoneQuerySnapshot = await _contactsCollection
          .where('phoneNumber', isGreaterThanOrEqualTo: query)
          .where('phoneNumber', isLessThan: query + 'z')
          .get();

      final nameResults = querySnapshot.docs
          .map((doc) => ContactModel.fromFirestore(doc))
          .toList();

      final phoneResults = phoneQuerySnapshot.docs
          .map((doc) => ContactModel.fromFirestore(doc))
          .toList();

      // Combine and remove duplicates
      final allResults = <String, ContactModel>{};
      for (final contact in nameResults) {
        allResults[contact.id] = contact;
      }
      for (final contact in phoneResults) {
        allResults[contact.id] = contact;
      }

      return allResults.values.toList();
    } catch (e) {
      throw ServerException(message: 'Failed to search contacts: $e');
    }
  }

  @override
  Future<void> addContact(ContactModel contact) async {
    try {
      await _contactsCollection.doc(contact.id).set(contact.toFirestore());
    } catch (e) {
      throw ServerException(message: 'Failed to add contact: $e');
    }
  }

  @override
  Future<void> updateContact(ContactModel contact) async {
    try {
      await _contactsCollection.doc(contact.id).update({
        ...contact.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw ServerException(message: 'Failed to update contact: $e');
    }
  }

  @override
  Future<void> deleteContact(String contactId) async {
    try {
      await _contactsCollection.doc(contactId).delete();
    } catch (e) {
      throw ServerException(message: 'Failed to delete contact: $e');
    }
  }

  @override
  Future<ContactModel> getContactById(String contactId) async {
    try {
      final doc = await _contactsCollection.doc(contactId).get();
      if (!doc.exists) {
        throw NotFoundException(message: 'Contact not found');
      }
      return ContactModel.fromFirestore(doc);
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw ServerException(message: 'Failed to get contact: $e');
    }
  }

  @override
  Future<ContactModel?> getContactByPhoneNumber(String phoneNumber) async {
    try {
      final querySnapshot = await _contactsCollection
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return null;
      }

      return ContactModel.fromFirestore(querySnapshot.docs.first);
    } catch (e) {
      throw ServerException(message: 'Failed to get contact by phone: $e');
    }
  }

  @override
  Future<List<ContactModel>> syncDeviceContacts() async {
    try {
      // Request permission
      final permission = await Permission.contacts.request();
      if (!permission.isGranted) {
        throw PermissionDeniedException(message: 'Contacts permission denied');
      }

      // Get device contacts
      final deviceContacts = await device_contacts.ContactsService.getContacts();
      final syncedContacts = <ContactModel>[];

      for (final deviceContact in deviceContacts) {
        if (deviceContact.phones?.isNotEmpty == true) {
          final phoneNumber = deviceContact.phones!.first.value!
              .replaceAll(RegExp(r'[^\d+]'), '');
          
          final contactModel = ContactModel(
            id: deviceContact.identifier ?? phoneNumber,
            name: deviceContact.displayName ?? 'Unknown',
            phoneNumber: phoneNumber,
            email: deviceContact.emails?.first.value,
            isOnline: false,
          );

          // Check if contact already exists
          final existingContact = await getContactByPhoneNumber(phoneNumber);
          if (existingContact == null) {
            await addContact(contactModel);
            syncedContacts.add(contactModel);
          }
        }
      }

      return syncedContacts;
    } catch (e) {
      if (e is PermissionDeniedException) rethrow;
      throw ServerException(message: 'Failed to sync device contacts: $e');
    }
  }

  @override
  Stream<List<ContactModel>> watchContactsStatus() {
    try {
      return _contactsCollection
          .orderBy('name')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => ContactModel.fromFirestore(doc))
              .toList());
    } catch (e) {
      throw ServerException(message: 'Failed to watch contacts: $e');
    }
  }
}