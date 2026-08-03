import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final String id;
  final String displayName;
  final String firstName;
  final String lastName;
  final List<String> phoneNumbers;
  final List<String> emails;
  final String? photo;
  final bool favorite;
  final DateTime? lastContacted;

  const Contact({
    required this.id,
    required this.displayName,
    this.firstName = '',
    this.lastName = '',
    this.phoneNumbers = const [],
    this.emails = const [],
    this.photo,
    this.favorite = false,
    this.lastContacted,
  });

  Contact copyWith({
    String? id,
    String? displayName,
    String? firstName,
    String? lastName,
    List<String>? phoneNumbers,
    List<String>? emails,
    String? photo,
    bool? favorite,
    DateTime? lastContacted,
  }) {
    return Contact(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumbers: phoneNumbers ?? this.phoneNumbers,
      emails: emails ?? this.emails,
      photo: photo ?? this.photo,
      favorite: favorite ?? this.favorite,
      lastContacted: lastContacted ?? this.lastContacted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        displayName,
        firstName,
        lastName,
        phoneNumbers,
        emails,
        photo,
        favorite,
        lastContacted,
      ];
}
