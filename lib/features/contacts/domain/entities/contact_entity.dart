// lib/features/contacts/domain/entities/contact_entity.dart

class ContactEntity {
  final String id;
  final String name;
  final String phoneNumber;
  final String? email;
  final String? profilePicture;
  final bool isOnline;
  final DateTime? lastSeen;
  final String? status;

  const ContactEntity({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.email,
    this.profilePicture,
    required this.isOnline,
    this.lastSeen,
    this.status,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ContactEntity &&
        other.id == id &&
        other.name == name &&
        other.phoneNumber == phoneNumber &&
        other.email == email &&
        other.profilePicture == profilePicture &&
        other.isOnline == isOnline &&
        other.lastSeen == lastSeen &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        phoneNumber.hashCode ^
        email.hashCode ^
        profilePicture.hashCode ^
        isOnline.hashCode ^
        lastSeen.hashCode ^
        status.hashCode;
  }

  @override
  String toString() {
    return 'ContactEntity{id: $id, name: $name, phoneNumber: $phoneNumber, email: $email, profilePicture: $profilePicture, isOnline: $isOnline, lastSeen: $lastSeen, status: $status}';
  }

  ContactEntity copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? email,
    String? profilePicture,
    bool? isOnline,
    DateTime? lastSeen,
    String? status,
  }) {
    return ContactEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      profilePicture: profilePicture ?? this.profilePicture,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      status: status ?? this.status,
    );
  }
}