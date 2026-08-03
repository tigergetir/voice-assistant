import '../../domain/entities/contact.dart';
import '../../domain/repository/contact_repository.dart';

class ContactRepositoryImpl implements ContactRepository {
  List<Contact>? _cache;
  DateTime? _lastCachedAt;
  final Map<String, String> _aliases = {
    'patron': 'Ahmet Yılmaz',
    'ev': 'Annem',
  };

  static final List<Contact> _initialContactsSeed = [
    Contact(
      id: 'c1',
      displayName: 'Ali Yılmaz',
      firstName: 'Ali',
      lastName: 'Yılmaz',
      phoneNumbers: ['+905551112233'],
      emails: ['ali.yilmaz@example.com'],
      favorite: true,
      lastContacted: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Contact(
      id: 'c2',
      displayName: 'Anne',
      firstName: 'Anne',
      lastName: '',
      phoneNumbers: ['+905552223344'],
      favorite: true,
      lastContacted: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Contact(
      id: 'c3',
      displayName: 'Baba',
      firstName: 'Baba',
      lastName: '',
      phoneNumbers: ['+905553334455'],
      favorite: true,
      lastContacted: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Contact(
      id: 'c4',
      displayName: 'Kardeş',
      firstName: 'Kardeş',
      lastName: '',
      phoneNumbers: ['+905554445566'],
      favorite: false,
      lastContacted: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Contact(
      id: 'c5',
      displayName: 'Mehmet Demir',
      firstName: 'Mehmet',
      lastName: 'Demir',
      phoneNumbers: ['+905555556677'],
      emails: ['mehmet.demir@example.com'],
      favorite: false,
      lastContacted: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    Contact(
      id: 'c6',
      displayName: 'Ayşe Kaya',
      firstName: 'Ayşe',
      lastName: 'Kaya',
      phoneNumbers: ['+905556667788'],
      favorite: true,
      lastContacted: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Contact(
      id: 'c7',
      displayName: 'Ahmet Yılmaz',
      firstName: 'Ahmet',
      lastName: 'Yılmaz',
      phoneNumbers: ['+905557778899'],
      emails: ['ahmet.yilmaz@company.com'],
      favorite: false,
      lastContacted: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  @override
  bool get isCached => _cache != null;

  @override
  DateTime? get lastCachedAt => _lastCachedAt;

  @override
  Future<List<Contact>> getContacts({bool forceRefresh = false}) async {
    if (_cache != null && !forceRefresh) {
      return List.unmodifiable(_cache!);
    }

    // Simulate reading contacts from device/source and updating cache
    _cache = List.from(_initialContactsSeed);
    _lastCachedAt = DateTime.now();
    return List.unmodifiable(_cache!);
  }

  @override
  Future<Contact?> getContactById(String id) async {
    final contacts = await getContacts();
    try {
      return contacts.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addOrUpdateContact(Contact contact) async {
    final contacts = await getContacts();
    final index = contacts.indexWhere((c) => c.id == contact.id);
    final mutableList = List<Contact>.from(contacts);

    if (index >= 0) {
      mutableList[index] = contact;
    } else {
      mutableList.add(contact);
    }

    _cache = mutableList;
    _lastCachedAt = DateTime.now();
  }

  @override
  Future<List<Contact>> getFavorites() async {
    final contacts = await getContacts();
    return contacts.where((c) => c.favorite).toList();
  }

  @override
  Future<List<Contact>> getRecentlyContacted() async {
    final contacts = await getContacts();
    final sorted = contacts.where((c) => c.lastContacted != null).toList();
    sorted.sort((a, b) => b.lastContacted!.compareTo(a.lastContacted!));
    return sorted;
  }

  @override
  Future<Map<String, String>> getAliases() async {
    return Map.unmodifiable(_aliases);
  }

  @override
  Future<void> setAlias(String aliasName, String targetName) async {
    _aliases[aliasName.toLowerCase().trim()] = targetName.trim();
  }

  @override
  Future<void> removeAlias(String aliasName) async {
    _aliases.remove(aliasName.toLowerCase().trim());
  }
}
