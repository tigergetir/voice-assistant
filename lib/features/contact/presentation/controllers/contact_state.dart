import 'package:equatable/equatable.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/contact_search_result.dart';

class ContactState extends Equatable {
  final int totalContacts;
  final bool isCached;
  final DateTime? lastCachedAt;
  final ContactSearchResult? lastSearchResult;
  final String? lastSearchQuery;
  final List<Contact> favorites;
  final List<Contact> recentlyContacted;
  final Map<String, String> aliases;
  final bool isLoading;

  const ContactState({
    this.totalContacts = 0,
    this.isCached = false,
    this.lastCachedAt,
    this.lastSearchResult,
    this.lastSearchQuery,
    this.favorites = const [],
    this.recentlyContacted = const [],
    this.aliases = const {},
    this.isLoading = false,
  });

  ContactState copyWith({
    int? totalContacts,
    bool? isCached,
    DateTime? lastCachedAt,
    ContactSearchResult? lastSearchResult,
    String? lastSearchQuery,
    List<Contact>? favorites,
    List<Contact>? recentlyContacted,
    Map<String, String>? aliases,
    bool? isLoading,
  }) {
    return ContactState(
      totalContacts: totalContacts ?? this.totalContacts,
      isCached: isCached ?? this.isCached,
      lastCachedAt: lastCachedAt ?? this.lastCachedAt,
      lastSearchResult: lastSearchResult ?? this.lastSearchResult,
      lastSearchQuery: lastSearchQuery ?? this.lastSearchQuery,
      favorites: favorites ?? this.favorites,
      recentlyContacted: recentlyContacted ?? this.recentlyContacted,
      aliases: aliases ?? this.aliases,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        totalContacts,
        isCached,
        lastCachedAt,
        lastSearchResult,
        lastSearchQuery,
        favorites,
        recentlyContacted,
        aliases,
        isLoading,
      ];
}
