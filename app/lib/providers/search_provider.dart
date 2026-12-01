import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../data/mock/mock_data.dart';
import '../data/models/models.dart';
import 'posts_provider.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.isLoading = false,
    this.error,
    this.posts = const <Post>[],
    this.rooms = const <Room>[],
    this.users = const <User>[],
    this.recentSearches = const <String>[],
    this.popularTopics = const <String>[],
  });

  final String query;
  final bool isLoading;
  final String? error;
  final List<Post> posts;
  final List<Room> rooms;
  final List<User> users;
  final List<String> recentSearches;
  final List<String> popularTopics;

  SearchState copyWith({
    String? query,
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<Post>? posts,
    List<Room>? rooms,
    List<User>? users,
    List<String>? recentSearches,
    List<String>? popularTopics,
  }) {
    return SearchState(
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      posts: posts ?? this.posts,
      rooms: rooms ?? this.rooms,
      users: users ?? this.users,
      recentSearches: recentSearches ?? this.recentSearches,
      popularTopics: popularTopics ?? this.popularTopics,
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  static const String _historyKey = 'immuno_recent_searches';

  @override
  SearchState build() {
    Future<void>.microtask(_init);
    return const SearchState();
  }

  Future<void> _init() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> stored = prefs.getStringList(_historyKey) ??
        MockSocialData.initialRecentSearches;
    final List<String> topics =
        await ref.read(postRepositoryProvider).getPopularTopics();
    state = state.copyWith(recentSearches: stored, popularTopics: topics);
  }

  Future<void> search(String rawQuery, {bool saveHistory = false}) async {
    final String query = rawQuery.trim();
    if (query.isEmpty) {
      state = state.copyWith(
        query: '',
        isLoading: false,
        clearError: true,
        posts: const <Post>[],
        rooms: const <Room>[],
        users: const <User>[],
      );
      return;
    }

    state = state.copyWith(query: query, isLoading: true, clearError: true);

    if (saveHistory) {
      await _addHistory(query);
    }

    try {
      final String viewerId = ref.read(sessionProvider).value?.id ?? 'u_kupu';
      final List<String> friendIds = await ref.read(friendIdsProvider.future);
      final List<Post> postResults = await ref
          .read(postRepositoryProvider)
          .searchPosts(query, viewerId: viewerId, friendIds: friendIds);
      final List<Room> roomResults =
          await ref.read(roomRepositoryProvider).searchRooms(query);
      final List<User> userResults =
          await ref.read(friendRepositoryProvider).searchUsers(query);

      if (state.query != query) return;
      state = state.copyWith(
        isLoading: false,
        posts: postResults,
        rooms: roomResults,
        users: userResults,
      );
    } catch (error) {
      if (state.query != query) return;
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<void> _addHistory(String query) async {
    final List<String> updated = <String>[
      query,
      ...state.recentSearches.where(
        (String item) => item.toLowerCase() != query.toLowerCase(),
      ),
    ].take(AppConstants.recentSearchMax).toList(growable: false);
    state = state.copyWith(recentSearches: updated);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, updated);
  }

  Future<void> clearHistory() async {
    state = state.copyWith(recentSearches: const <String>[]);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, const <String>[]);
  }
}

final NotifierProvider<SearchNotifier, SearchState> searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);
