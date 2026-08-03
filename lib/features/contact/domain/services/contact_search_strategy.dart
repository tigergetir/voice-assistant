import '../entities/contact.dart';
import '../entities/contact_search_result.dart';

abstract class ContactSearchStrategy {
  /// Searches contacts using a specific matching strategy.
  Future<ContactSearchResult> search({
    required String query,
    required List<Contact> contacts,
    required Map<String, String> aliases,
  });
}
