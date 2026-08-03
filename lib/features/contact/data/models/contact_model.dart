import '../../domain/entities/contact.dart';

class ContactModel {
  final String id;
  final String displayName;
  final String firstName;
  final String lastName;
  final List<String> phoneNumbers;
  final List<String> emails;
  final String? photo;
  final bool favorite;
  final DateTime? lastContacted;

  const ContactModel({
    required this.id,
    required this.displayName,
    required this.firstName,
    required this.lastName,
    required this.phoneNumbers,
    required this.emails,
    this.photo,
    required this.favorite,
    this.lastContacted,
  });

  factory ContactModel.fromEntity(Contact entity) {
    return ContactModel(
      id: entity.id,
      displayName: entity.displayName,
      firstName: entity.firstName,
      lastName: entity.lastName,
      phoneNumbers: entity.phoneNumbers,
      emails: entity.emails,
      photo: entity.photo,
      favorite: entity.favorite,
      lastContacted: entity.lastContacted,
    );
  }

  Contact toEntity() {
    return Contact(
      id: id,
      displayName: displayName,
      firstName: firstName,
      lastName: lastName,
      phoneNumbers: phoneNumbers,
      emails: emails,
      photo: photo,
      favorite: favorite,
      lastContacted: lastContacted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumbers': phoneNumbers,
      'emails': emails,
      'photo': photo,
      'favorite': favorite,
      'lastContacted': lastContacted?.toIso8601String(),
    };
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'] as String,
      displayName: json['displayName'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNumbers: (json['phoneNumbers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      emails: (json['emails'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      photo: json['photo'] as String?,
      favorite: json['favorite'] as bool? ?? false,
      lastContacted: json['lastContacted'] != null
          ? DateTime.tryParse(json['lastContacted'] as String)
          : null,
    );
  }
}
