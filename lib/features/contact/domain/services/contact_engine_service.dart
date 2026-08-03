import '../entities/contact.dart';
import '../entities/contact_search_result.dart';
import '../matcher/contact_matcher.dart';
import '../parser/contact_parser.dart';
import '../repository/contact_repository.dart';
import 'contact_search_strategy.dart';
import 'fuzzy_contact_search_strategy.dart';

class ContactEngineService {
  final ContactRepository repository;
  ContactSearchStrategy _searchStrategy;

  ContactEngineService({
    required this.repository,
    ContactSearchStrategy? searchStrategy,
  }) : _searchStrategy = searchStrategy ?? const FuzzyContactSearchStrategy();

  /// Allows dynamically changing search strategy (e.g. swapping fuzzy matcher with AI matcher)
  void setSearchStrategy(ContactSearchStrategy strategy) {
    _searchStrategy = strategy;
  }

  /// Initializes engine and loads contacts into cache
  Future<List<Contact>> init() async {
    return await repository.getContacts(forceRefresh: false);
  }

  /// Forces refreshing and re-caching contacts
  Future<List<Contact>> refreshCache() async {
    return await repository.getContacts(forceRefresh: true);
  }

  /// Reads cached contacts
  Future<List<Contact>> getContacts() async {
    return await repository.getContacts();
  }

  /// Adds or updates a contact in the phonebook
  Future<void> updateContact(Contact contact) async {
    await repository.addOrUpdateContact(contact);
  }

  /// Searches for a contact from a raw command (e.g. "Ali'yi ara" or "Annemi ara")
  Future<ContactSearchResult> searchFromCommand(String commandText) async {
    final extractedName = ContactParser.extractContactName(commandText);
    if (extractedName.isEmpty) {
      return searchContact(commandText);
    }
    return searchContact(extractedName);
  }

  /// Searches for a contact by query name using the current search strategy
  Future<ContactSearchResult> searchContact(String query) async {
    final contacts = await repository.getContacts();
    final aliases = await repository.getAliases();

    return await _searchStrategy.search(
      query: query,
      contacts: contacts,
      aliases: aliases,
    );
  }

  /// Finds close matches for a name and returns similarity score
  Future<List<ContactSearchResult>> findSimilarContacts(String name, {double minScore = 0.4}) async {
    final contacts = await repository.getContacts();
    final stopwatch = Stopwatch()..start();

    final results = <ContactSearchResult>[];
    for (final contact in contacts) {
      final score = ContactMatcher.calculateSimilarity(name, contact.displayName);
      if (score >= minScore) {
        results.add(ContactSearchResult(
          contact: contact,
          matchScore: score,
          matchedText: contact.displayName,
          searchTime: stopwatch.elapsed,
          status: score >= 0.9
              ? ContactSearchResult.notFound(name, stopwatch.elapsed).status
              : ContactSearchResult.notFound(name, stopwatch.elapsed).status,
        ));
      }
    }

    results.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    return results;
  }

  /// Gets favorite contacts
  Future<List<Contact>> getFavorites() async {
    return await repository.getFavorites();
  }

  /// Gets recently contacted people
  Future<List<Contact>> getRecentlyContacted() async {
    return await repository.getRecentlyContacted();
  }

  /// Adds or updates user alias
  Future<void> setAlias(String aliasName, String targetName) async {
    await repository.setAlias(aliasName, targetName);
  }

  /// Gets total contact count
  Future<int> getContactCount() async {
    final contacts = await repository.getContacts();
    return contacts.length;
  }

  /// Disposes service resources
  Future<void> dispose() async {}
}
