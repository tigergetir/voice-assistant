import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository/contact_repository_impl.dart';
import '../../domain/entities/contact_search_result.dart';
import '../../domain/repository/contact_repository.dart';
import '../../domain/services/contact_engine.dart';
import '../../domain/services/contact_engine_service.dart';
import 'contact_state.dart';

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return ContactRepositoryImpl();
});

final contactEngineServiceProvider = Provider<ContactEngineService>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return ContactEngineService(repository: repository);
});

final contactEngineProvider = Provider<ContactEngine>((ref) {
  final service = ref.watch(contactEngineServiceProvider);
  return ContactEngine(service);
});

class ContactController extends StateNotifier<ContactState> {
  final ContactEngineService _service;

  ContactController(this._service) : super(const ContactState()) {
    init();
  }

  Future<void> init() async {
    state = state.copyWith(isLoading: true);
    final contacts = await _service.init();
    final favorites = await _service.getFavorites();
    final recentlyContacted = await _service.getRecentlyContacted();
    final aliases = await _service.repository.getAliases();

    state = state.copyWith(
      totalContacts: contacts.length,
      isCached: _service.repository.isCached,
      lastCachedAt: _service.repository.lastCachedAt,
      favorites: favorites,
      recentlyContacted: recentlyContacted,
      aliases: aliases,
      isLoading: false,
    );
  }

  Future<ContactSearchResult> searchFromCommand(String rawCommand) async {
    final result = await _service.searchFromCommand(rawCommand);
    state = state.copyWith(
      lastSearchQuery: rawCommand,
      lastSearchResult: result,
    );
    return result;
  }

  Future<ContactSearchResult> searchContact(String name) async {
    final result = await _service.searchContact(name);
    state = state.copyWith(
      lastSearchQuery: name,
      lastSearchResult: result,
    );
    return result;
  }

  Future<void> refreshCache() async {
    state = state.copyWith(isLoading: true);
    final contacts = await _service.refreshCache();
    state = state.copyWith(
      totalContacts: contacts.length,
      isCached: _service.repository.isCached,
      lastCachedAt: _service.repository.lastCachedAt,
      isLoading: false,
    );
  }

  Future<void> addAlias(String aliasName, String targetName) async {
    await _service.setAlias(aliasName, targetName);
    final aliases = await _service.repository.getAliases();
    state = state.copyWith(aliases: aliases);
  }
}

final contactControllerProvider =
    StateNotifierProvider<ContactController, ContactState>((ref) {
  final service = ref.watch(contactEngineServiceProvider);
  return ContactController(service);
});
