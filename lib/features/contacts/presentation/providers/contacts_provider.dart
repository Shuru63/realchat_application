// lib/features/contacts/presentation/providers/contact_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/usecases/get_contacts.dart';
import '../../domain/usecases/search_contacts.dart';
import '../../domain/usecases/add_contact.dart';
import '../../domain/usecases/sync_device_contacts.dart';
import '../../domain/usecases/get_contact_by_phone.dart';
import '../../data/datasources/contact_remote_datasource.dart';
import '../../data/repositories/contact_repository_impl.dart';
import 'contact_state.dart';

// Data source providers
final contactRemoteDataSourceProvider = Provider<ContactRemoteDataSource>((ref) {
  return ContactRemoteDataSourceImpl(
    firestore: FirebaseFirestore.instance,
    firebaseAuth: FirebaseAuth.instance,
  );
});

// Repository provider
final contactRepositoryProvider = Provider<ContactRepositoryImpl>((ref) {
  return ContactRepositoryImpl(
    remoteDataSource: ref.read(contactRemoteDataSourceProvider),
    networkInfo: ref.read(networkInfoProvider),
  );
});

// Use case providers
final getContactsUseCaseProvider = Provider<GetContacts>((ref) {
  return GetContacts(ref.read(contactRepositoryProvider));
});

final searchContactsUseCaseProvider = Provider<SearchContacts>((ref) {
  return SearchContacts(ref.read(contactRepositoryProvider));
});

final addContactUseCaseProvider = Provider<AddContact>((ref) {
  return AddContact(ref.read(contactRepositoryProvider));
});

final syncDeviceContactsUseCaseProvider = Provider<SyncDeviceContacts>((ref) {
  return SyncDeviceContacts(ref.read(contactRepositoryProvider));
});

final getContactByPhoneUseCaseProvider = Provider<GetContactByPhoneNumber>((ref) {
  return GetContactByPhoneNumber(ref.read(contactRepositoryProvider));
});

// State notifier provider
final contactNotifierProvider = StateNotifierProvider<ContactNotifier, ContactState>((ref) {
  return ContactNotifier(
    getContacts: ref.read(getContactsUseCaseProvider),
    searchContacts: ref.read(searchContactsUseCaseProvider),
    addContact: ref.read(addContactUseCaseProvider),
    syncDeviceContacts: ref.read(syncDeviceContactsUseCaseProvider),
    getContactByPhone: ref.read(getContactByPhoneUseCaseProvider),
    repository: ref.read(contactRepositoryProvider),
  );
});

// Search query provider
final contactSearchQueryProvider = StateProvider<String>((ref) => '');

// Filtered contacts provider
final filteredContactsProvider = Provider<List<ContactEntity>>((ref) {
  final contacts = ref.watch(contactNotifierProvider).contacts;
  final searchQuery = ref.watch(contactSearchQueryProvider).toLowerCase();
  
  if (searchQuery.isEmpty) {
    return contacts;
  }
  
  return contacts.where((contact) {
    return contact.name.toLowerCase().contains(searchQuery) ||
           contact.phoneNumber.contains(searchQuery);
  }).toList();
});

// Online contacts provider
final onlineContactsProvider = Provider<List<ContactEntity>>((ref) {
  final contacts = ref.watch(contactNotifierProvider).contacts;
  return contacts.where((contact) => contact.isOnline).toList();
});

// Contact by phone provider
final contactByPhoneProvider = FutureProvider.family<ContactEntity?, String>((ref, phoneNumber) async {
  final useCase = ref.read(getContactByPhoneUseCaseProvider);
  final result = await useCase(phoneNumber);
  return result.fold(
    (failure) => null,
    (contact) => contact,
  );
});

// Selected contact provider
final selectedContactProvider = StateProvider<ContactEntity?>((ref) => null);