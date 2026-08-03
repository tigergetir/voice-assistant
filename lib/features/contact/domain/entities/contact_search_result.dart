import 'package:equatable/equatable.dart';
import 'contact.dart';
import 'contact_search_status.dart';

class ContactSearchResult extends Equatable {
  final Contact? contact;
  final double matchScore;
  final String matchedText;
  final Duration searchTime;
  final ContactSearchStatus status;
  final List<Contact> candidates;

  const ContactSearchResult({
    this.contact,
    required this.matchScore,
    required this.matchedText,
    required this.searchTime,
    required this.status,
    this.candidates = const [],
  });

  factory ContactSearchResult.notFound(String rawQuery, Duration time) {
    return ContactSearchResult(
      contact: null,
      matchScore: 0.0,
      matchedText: rawQuery,
      searchTime: time,
      status: ContactSearchStatus.notFound,
    );
  }

  @override
  List<Object?> get props => [
        contact,
        matchScore,
        matchedText,
        searchTime,
        status,
        candidates,
      ];
}
