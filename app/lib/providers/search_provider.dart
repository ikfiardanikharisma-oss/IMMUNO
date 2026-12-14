import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../data/mock/mock_data.dart';
import '../data/models/models.dart';
import '../data/repositories/post_repository.dart';
import 'posts_provider.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.isLoading = false,
    this.error,
    this.posts = const <Post>[],
    this.hasMorePosts = false,
    this.nextCursor,
    this.isLoadingMore = false,
    this.rooms = const <Room>[],
    this.users = const <User>[],
    this.recentSearches = const <String>[],
    this.popularTopics = const <String>[],
  });

  final String query;
  final bool isLoading;
  final String? error;
  final List<Post> posts;
  final bool hasMorePosts;
  final String? nextCursor;
  final bool isLoadingMore;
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
    bool? hasMorePosts,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isLoadingMore,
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
      hasMorePosts: hasMorePosts ?? this.hasMorePosts,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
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
        hasMorePosts: false,
        clearNextCursor: true,
        isLoadingMore: false,
        rooms: const <Room>[],
        users: const <User>[],
      );
      return;
    }

    if (query.length < 2) {
      state = state.copyWith(
        query: query,
        isLoading: false,
        error: 'Kata kunci pencarian minimal 2 karakter.',
        posts: const <Post>[],
        hasMorePosts: false,
        clearNextCursor: true,
      );
      return;
    }

    state = state.copyWith(
      query: query,
      isLoading: true,
      clearError: true,
      clearNextCursor: true,
    );

    if (saveHistory) {
      await _addHistory(query);
    }

    try {
      final String viewerId = ref.read(sessionProvider).value?.id ?? 'u_kupu';
      final List<String> friendIds = await ref.read(friendIdsProvider.future);
      final FeedPage postPage = await ref
          .read(postRepositoryProvider)
          .searchPostsPage(query, viewerId: viewerId, friendIds: friendIds);
      final List<Room> roomResults =
          await ref.read(roomRepositoryProvider).searchRooms(query);
      final List<User> userResults =
          await ref.read(friendRepositoryProvider).searchUsers(query);

      if (state.query != query) return;
      state = state.copyWith(
        isLoading: false,
        posts: postPage.items,
        hasMorePosts: postPage.hasMore,
        nextCursor: postPage.nextCursor,
        rooms: roomResults,
        users: userResults,
      );
    } catch (error) {
      if (state.query != query) return;
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<void> loadMorePosts() async {
    if (state.isLoadingMore ||
        !state.hasMorePosts ||
        state.query.trim().length < 2) {
      return;
    }
    state = state.copyWith(isLoadingMore: true);
    try {
      final String viewerId = ref.read(sessionProvider).value?.id ?? 'u_kupu';
      final List<String> friendIds = await ref.read(friendIdsProvider.future);
      final FeedPage next = await ref
          .read(postRepositoryProvider)
          .searchPostsPage(
            state.query,
            viewerId: viewerId,
            friendIds: friendIds,
            cursor: state.nextCursor,
          );
      state = state.copyWith(
        posts: <Post>[...state.posts, ...next.items],
        hasMorePosts: next.hasMore,
        nextCursor: next.nextCursor,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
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
