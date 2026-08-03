import '../entities/contact.dart';

abstract class ContactRepository {
  Future<List<Contact>> getContacts({bool forceRefresh = false});
  Future<Contact?> getContactById(String id);
  Future<void> addOrUpdateContact(Contact contact);
  Future<List<Contact>> getFavorites();
  Future<List<Contact>> getRecentlyContacted();
  Future<Map<String, String>> getAliases();
  Future<void> setAlias(String aliasName, String targetName);
  Future<void> removeAlias(String aliasName);
  bool get isCached;
  DateTime? get lastCachedAt;
}
