import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/contact/data/repository/contact_repository_impl.dart';
import 'package:jarvis/features/contact/domain/entities/contact.dart';
import 'package:jarvis/features/contact/domain/entities/contact_search_status.dart';
import 'package:jarvis/features/contact/domain/matcher/contact_matcher.dart';
import 'package:jarvis/features/contact/domain/parser/contact_parser.dart';
import 'package:jarvis/features/contact/domain/services/contact_engine_service.dart';

void main() {
  late ContactRepositoryImpl repository;
  late ContactEngineService engineService;

  setUp(() async {
    repository = ContactRepositoryImpl();
    engineService = ContactEngineService(repository: repository);
    await engineService.init();
  });

  group('Sprint 13 - Contact Engine Unit Tests', () {
    test('1. ContactParser extracts contact names correctly', () {
      expect(ContactParser.extractContactName("Ali'yi ara"), 'Ali');
      expect(ContactParser.extractContactName("Annemi ara"), 'Anne');
      expect(ContactParser.extractContactName("Babamı ara"), 'Baba');
      expect(ContactParser.extractContactName("Mehmet'i ara"), 'Mehmet');
      expect(ContactParser.extractContactName("Ayşe'yi ara"), 'Ayşe');
      expect(ContactParser.extractContactName("Kardeşimi ara"), 'Kardeş');
      expect(ContactParser.extractContactName("Patronu ara"), 'Patron');
    });

    test('2. ContactMatcher matches names, relations and produces similarity scores', () {
      final aliScore = ContactMatcher.calculateSimilarity('Ali', 'Ali Yılmaz');
      expect(aliScore, greaterThanOrEqualTo(0.9));

      final anneScore = ContactMatcher.calculateSimilarity('Annem', 'Anne');
      expect(anneScore, equals(1.0));

      final babaScore = ContactMatcher.calculateSimilarity('Babam', 'Baba');
      expect(babaScore, equals(1.0));

      final kardesScore = ContactMatcher.calculateSimilarity('Kardeşim', 'Kardeş');
      expect(kardesScore, equals(1.0));
    });

    test('3. Searches "Ali\'yi ara" and matches "Ali Yılmaz"', () async {
      final result = await engineService.searchFromCommand("Ali'yi ara");
      expect(result.contact, isNotNull);
      expect(result.contact!.displayName, equals('Ali Yılmaz'));
      expect(result.matchScore, greaterThanOrEqualTo(0.9));
      expect(
        result.status == ContactSearchStatus.exactMatch ||
            result.status == ContactSearchStatus.fuzzyMatch,
        isTrue,
      );
    });

    test('4. Searches "Annemi ara" and matches "Anne"', () async {
      final result = await engineService.searchFromCommand("Annemi ara");
      expect(result.contact, isNotNull);
      expect(result.contact!.displayName, equals('Anne'));
      expect(result.matchScore, equals(1.0));
    });

    test('5. Searches "Babamı ara" and matches "Baba"', () async {
      final result = await engineService.searchFromCommand("Babamı ara");
      expect(result.contact, isNotNull);
      expect(result.contact!.displayName, equals('Baba'));
      expect(result.matchScore, equals(1.0));
    });

    test('6. Searches "Mehmet\'i ara" and matches "Mehmet Demir"', () async {
      final result = await engineService.searchFromCommand("Mehmet'i ara");
      expect(result.contact, isNotNull);
      expect(result.contact!.displayName, equals('Mehmet Demir'));
      expect(result.matchScore, greaterThanOrEqualTo(0.85));
    });

    test('7. Searches "Ayşe\'yi ara" and matches "Ayşe Kaya"', () async {
      final result = await engineService.searchFromCommand("Ayşe'yi ara");
      expect(result.contact, isNotNull);
      expect(result.contact!.displayName, equals('Ayşe Kaya'));
      expect(result.matchScore, greaterThanOrEqualTo(0.85));
    });

    test('8. Searches custom alias "Patron" and matches "Ahmet Yılmaz"', () async {
      final result = await engineService.searchContact('Patron');
      expect(result.contact, isNotNull);
      expect(result.contact!.displayName, equals('Ahmet Yılmaz'));
      expect(result.status, equals(ContactSearchStatus.aliasMatch));
      expect(result.matchScore, equals(1.0));
    });

    test('9. Searches unrecognized/unknown person and returns notFound status', () async {
      final result = await engineService.searchFromCommand("Zeynep'i ara");
      expect(result.contact, isNull);
      expect(result.status, equals(ContactSearchStatus.notFound));
      expect(result.matchScore, equals(0.0));
    });

    test('10. Caching and refreshing contacts', () async {
      expect(repository.isCached, isTrue);

      final initialCount = await engineService.getContactCount();
      expect(initialCount, equals(7));

      await engineService.updateContact(const Contact(
        id: 'c8',
        displayName: 'Zeynep Çelik',
        firstName: 'Zeynep',
        lastName: 'Çelik',
        phoneNumbers: ['+905559990011'],
      ));

      final updatedCount = await engineService.getContactCount();
      expect(updatedCount, equals(8));

      final searchUpdated = await engineService.searchFromCommand("Zeynep'i ara");
      expect(searchUpdated.contact, isNotNull);
      expect(searchUpdated.contact!.displayName, equals('Zeynep Çelik'));
    });

    test('11. Retrieves favorites and recently contacted', () async {
      final favorites = await engineService.getFavorites();
      expect(favorites.length, greaterThanOrEqualTo(3));
      expect(favorites.any((c) => c.displayName == 'Anne'), isTrue);

      final recent = await engineService.getRecentlyContacted();
      expect(recent.isNotEmpty, isTrue);
    });
  });
}
