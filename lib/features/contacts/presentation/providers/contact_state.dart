// lib/features/contacts/presentation/providers/contact_state.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/usecases/get_contacts.dart';
import '../../domain/usecases/search_contacts.dart';
import '../../domain/usecases/add_contact.dart';
import '../../domain/usecases/sync_device_contacts.dart';
import '../../domain/usecases/get_contact_by_phone.dart';
import '../../data/repositories/contact_repository_impl.dart';

enum ContactStatus { initial, loading, loaded, error }

class ContactState {
  final ContactStatus status;
  final List<ContactEntity> contacts;
  final String? errorMessage;
  final bool isSyncing;

  const ContactState({
    this.status = ContactStatus.initial,
    this.contacts = const [],
    this.errorMessage,
    this.isSyncing = false,
  });

  ContactState copyWith({
    ContactStatus? status,
    List<ContactEntity>? contacts,
    String? errorMessage,
    bool? isSyncing,
  }) {
    return ContactState(
      status: status ?? this.status,
      contacts: contacts ?? this.contacts,
      errorMessage: errorMessage,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }
}

class ContactNotifier extends StateNotifier<ContactState> {
  final GetContacts getContacts;
  final SearchContacts searchContacts;
  final AddContact addContact;
  final SyncDeviceContacts syncDeviceContacts;
  final GetContactByPhoneNumber getContactByPhone;
  final ContactRepositoryImpl repository;

  ContactNotifier({
    required this.getContacts,
    required this.searchContacts,
    required this.addContact,
    required this.syncDeviceContacts,
    required this.getContactByPhone,
    required this.repository,
  }) : super(const ContactState()) {
    _initializeContactsStream();
  }

  void _initializeContactsStream() {
    repository.watchContactsStatus().listen(
      (result) {
        result.fold(
          (failure) {
            state = state.copyWith(
              status: ContactStatus.error,
              errorMessage: failure.message,
            );
          },
          (contacts) {
            state = state.copyWith(
              status: ContactStatus.loaded,
              contacts: contacts,
              errorMessage: null,
            );
          },
        );
      },
      onError: (error) {
        state = state.copyWith(
          status: ContactStatus.error,
          errorMessage: error.toString(),
        );
      },
    );
  }

  Future<void> loadContacts() async {
    state = state.copyWith(status: ContactStatus.loading);
    
    final result = await getContacts(NoParams());
    result.fold(
      (failure) {
        state = state.copyWith(
          status: ContactStatus.error,
          errorMessage: failure.message,
        );
      },
      (contacts) {
        state = state.copyWith(
          status: ContactStatus.loaded,
          contacts: contacts,
          errorMessage: null,
        );
      },
    );
  }

  Future<void> searchContactsQuery(String query) async {
    if (query.isEmpty) {
      await loadContacts();
      return;
    }

    state = state.copyWith(status: ContactStatus.loading);
    
    final result = await searchContacts(query);
    result.fold(
      (failure) {
        state = state.copyWith(
          status: ContactStatus.error,
          errorMessage: failure.message,
        );
      },
      (contacts) {
        state = state.copyWith(
          status: ContactStatus.loaded,
          contacts: contacts,
          errorMessage: null,
        );
      },
    );
  }

  Future<bool> addNewContact(ContactEntity contact) async {
    final result = await addContact(contact);
    return result.fold(
      (failure) {
        state = state.copyWith(
          errorMessage: failure.message,
        );
        return false;
      },
      (_) {
        // Contact will be automatically added via stream
        return true;
      },
    );
  }

  Future<void> syncContacts() async {
    state = state.copyWith(isSyncing: true);
    
    final result = await syncDeviceContacts(NoParams());
    result.fold(
      (failure) {
        state = state.copyWith(
          isSyncing: false,
          errorMessage: failure.message,
        );
      },
      (syncedContacts) {
        state = state.copyWith(
          isSyncing: false,
          errorMessage: null,
        );
      },
    );
  }

  Future<ContactEntity?> findContactByPhone(String phoneNumber) async {
    final result = await getContactByPhone(phoneNumber);
    return result.fold(
      (failure) => null,
      (contact) => contact,
    );
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}