import '../entities/contact.dart';
import '../entities/contact_search_result.dart';
import '../entities/contact_search_status.dart';
import '../matcher/contact_matcher.dart';
import 'contact_search_strategy.dart';

class FuzzyContactSearchStrategy implements ContactSearchStrategy {
  final double minConfidenceThreshold;

  const FuzzyContactSearchStrategy({
    this.minConfidenceThreshold = 0.5,
  });

  @override
  Future<ContactSearchResult> search({
    required String query,
    required List<Contact> contacts,
    required Map<String, String> aliases,
  }) async {
    final stopwatch = Stopwatch()..start();
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty || contacts.isEmpty) {
      stopwatch.stop();
      return ContactSearchResult.notFound(query, stopwatch.elapsed);
    }

    final normQuery = ContactMatcher.normalize(cleanQuery);

    // 1. Alias lookup check (e.g. "patron" -> "Ahmet Yılmaz")
    if (aliases.containsKey(normQuery)) {
      final targetName = aliases[normQuery]!;
      final aliasResult = await _searchTargetName(targetName, contacts, stopwatch);
      if (aliasResult.contact != null) {
        return ContactSearchResult(
          contact: aliasResult.contact,
          matchScore: 1.0,
          matchedText: '${aliasResult.contact!.displayName} (Takma ad: $cleanQuery)',
          searchTime: stopwatch.elapsed,
          status: ContactSearchStatus.aliasMatch,
          candidates: aliasResult.candidates,
        );
      }
    }

    // 2. Exact match check
    final exactMatches = <Contact>[];
    for (final contact in contacts) {
      final normDisplay = ContactMatcher.normalize(contact.displayName);
      final normFirst = ContactMatcher.normalize(contact.firstName);

      if (normDisplay == normQuery || (normFirst.isNotEmpty && normFirst == normQuery)) {
        exactMatches.add(contact);
      }
    }

    if (exactMatches.length == 1) {
      stopwatch.stop();
      return ContactSearchResult(
        contact: exactMatches.first,
        matchScore: 1.0,
        matchedText: exactMatches.first.displayName,
        searchTime: stopwatch.elapsed,
        status: ContactSearchStatus.exactMatch,
        candidates: exactMatches,
      );
    } else if (exactMatches.length > 1) {
      stopwatch.stop();
      return ContactSearchResult(
        contact: null,
        matchScore: 1.0,
        matchedText: normQuery,
        searchTime: stopwatch.elapsed,
        status: ContactSearchStatus.multipleFound,
        candidates: exactMatches,
      );
    }

    // 3. Match score calculation for all contacts
    final ScoredMatchList matches = [];

    for (final contact in contacts) {
      double score = ContactMatcher.calculateSimilarity(normQuery, contact.displayName);

      if (contact.firstName.isNotEmpty) {
        final firstScore = ContactMatcher.calculateSimilarity(normQuery, contact.firstName);
        if (firstScore > score) score = firstScore;
      }

      if (score >= minConfidenceThreshold) {
        matches.add(_ScoredContact(contact: contact, score: score));
      }
    }

    stopwatch.stop();

    if (matches.isEmpty) {
      return ContactSearchResult.notFound(query, stopwatch.elapsed);
    }

    // Sort candidates descending by score
    matches.sort((a, b) => b.score.compareTo(a.score));

    final bestMatch = matches.first;
    final candidates = matches.map((m) => m.contact).toList();

    // Check if multiple matches have identical high score
    final topMatchesCount = matches.where((m) => m.score == bestMatch.score).length;
    final status = topMatchesCount > 1
        ? ContactSearchStatus.multipleFound
        : (bestMatch.score >= 0.9
            ? ContactSearchStatus.exactMatch
            : ContactSearchStatus.fuzzyMatch);

    return ContactSearchResult(
      contact: bestMatch.contact,
      matchScore: bestMatch.score,
      matchedText: bestMatch.contact.displayName,
      searchTime: stopwatch.elapsed,
      status: status,
      candidates: candidates,
    );
  }

  Future<ContactSearchResult> _searchTargetName(
    String targetName,
    List<Contact> contacts,
    Stopwatch stopwatch,
  ) async {
    final normTarget = ContactMatcher.normalize(targetName);
    for (final contact in contacts) {
      if (ContactMatcher.normalize(contact.displayName) == normTarget ||
          ContactMatcher.normalize(contact.firstName) == normTarget) {
        return ContactSearchResult(
          contact: contact,
          matchScore: 1.0,
          matchedText: contact.displayName,
          searchTime: stopwatch.elapsed,
          status: ContactSearchStatus.exactMatch,
        );
      }
    }

    // Fallback: search target with similarity
    double bestScore = 0.0;
    Contact? bestContact;
    for (final contact in contacts) {
      final score = ContactMatcher.calculateSimilarity(normTarget, contact.displayName);
      if (score > bestScore) {
        bestScore = score;
        bestContact = contact;
      }
    }

    return ContactSearchResult(
      contact: bestContact,
      matchScore: bestScore,
      matchedText: bestContact?.displayName ?? targetName,
      searchTime: stopwatch.elapsed,
      status: bestContact != null ? ContactSearchStatus.fuzzyMatch : ContactSearchStatus.notFound,
    );
  }
}

class _ScoredContact {
  final Contact contact;
  final double score;

  _ScoredContact({required this.contact, required this.score});
}

typedef ScoredMatchList = List<_ScoredContact>;
