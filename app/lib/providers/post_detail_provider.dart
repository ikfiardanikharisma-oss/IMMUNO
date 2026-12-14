import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/models.dart';
import '../data/repositories/comment_repository.dart';
import 'posts_provider.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

class PostDetailNotifier extends AsyncNotifier<Post?> {
  PostDetailNotifier(this.postId);

  final String postId;

  @override
  Future<Post?> build() async {
    final String viewerId = ref.watch(sessionProvider).value?.id ?? 'u_kupu';
    final List<String> friendIds = await ref.watch(friendIdsProvider.future);
    return ref
        .read(postRepositoryProvider)
        .getPostById(postId, viewerId: viewerId, friendIds: friendIds);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<Post?>();
    state = await AsyncValue.guard(() => build());
  }

  void setOptimistic(Post post) {
    if (state.hasValue) {
      state = AsyncData<Post?>(post);
    }
  }

  void adjustCommentCount(int delta) {
    final Post? current = state.value;
    if (current == null) return;
    state = AsyncData<Post?>(
      current.copyWith(
        commentCount: (current.commentCount + delta).clamp(0, 99999),
      ),
    );
  }
}

final postDetailProvider =
    AsyncNotifierProvider.family<PostDetailNotifier, Post?, String>(
      PostDetailNotifier.new,
    );

class CommentsState {
  const CommentsState({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.isLoadingMore = false,
  });

  final List<Comment> items;
  final bool hasMore;
  final String? nextCursor;
  final bool isLoadingMore;

  CommentsState copyWith({
    List<Comment>? items,
    bool? hasMore,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isLoadingMore,
  }) {
    return CommentsState(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class PostCommentsNotifier extends AsyncNotifier<CommentsState> {
  PostCommentsNotifier(this.postId);

  final String postId;

  @override
  Future<CommentsState> build() async {
    final CommentPage page =
        await ref.read(commentRepositoryProvider).getCommentsPage(postId);
    return CommentsState(
      items: page.items,
      hasMore: page.hasMore,
      nextCursor: page.nextCursor,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading<CommentsState>();
    state = await AsyncValue.guard(() => build());
  }

  Future<void> loadMore() async {
    final CommentsState? current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    state = AsyncData<CommentsState>(current.copyWith(isLoadingMore: true));
    try {
      final CommentPage next = await ref
          .read(commentRepositoryProvider)
          .getCommentsPage(postId, cursor: current.nextCursor);
      state = AsyncData<CommentsState>(
        CommentsState(
          items: <Comment>[...current.items, ...next.items],
          hasMore: next.hasMore,
          nextCursor: next.nextCursor,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData<CommentsState>(current.copyWith(isLoadingMore: false));
      rethrow;
    }
  }

  Future<void> addComment({
    required CommentKind kind,
    required String content,
  }) async {
    final User author = ref.read(sessionProvider).value ??
        const User(id: 'u_kupu', email: '', username: 'kupu_ungu');
    final Comment created =
        await ref.read(commentRepositoryProvider).addComment(
              postId: postId,
              author: author,
              kind: kind,
              content: content,
            );
    final CommentsState? current = state.value;
    if (current != null) {
      state = AsyncData<CommentsState>(
        current.copyWith(items: <Comment>[...current.items, created]),
      );
    }
    ref.read(postDetailProvider(postId).notifier).adjustCommentCount(1);
    ref.read(feedProvider.notifier).adjustCommentCount(postId, 1);
  }

  Future<void> toggleLike(String commentId) async {
    final Comment updated =
        await ref.read(commentRepositoryProvider).toggleCommentLike(commentId);
    final CommentsState? current = state.value;
    if (current != null) {
      state = AsyncData<CommentsState>(
        current.copyWith(
          items: current.items
              .map((Comment c) => c.id == commentId ? updated : c)
              .toList(growable: false),
        ),
      );
    }
  }

  Future<void> deleteComment(String commentId) async {
    final String viewerId = ref.read(sessionProvider).value?.id ?? 'u_kupu';
    final CommentsState? previous = state.value;
    final bool removedOptimistically =
        previous != null && previous.items.any((Comment c) => c.id == commentId);

    if (removedOptimistically) {
      state = AsyncData<CommentsState>(
        previous.copyWith(
          items: previous.items
              .where((Comment c) => c.id != commentId)
              .toList(growable: false),
        ),
      );
      ref.read(postDetailProvider(postId).notifier).adjustCommentCount(-1);
      ref.read(feedProvider.notifier).adjustCommentCount(postId, -1);
    }

    try {
      await ref
          .read(commentRepositoryProvider)
          .deleteComment(commentId: commentId, viewerId: viewerId);
    } catch (_) {
      if (removedOptimistically) {
        state = AsyncData<CommentsState>(previous);
        ref.read(postDetailProvider(postId).notifier).adjustCommentCount(1);
        ref.read(feedProvider.notifier).adjustCommentCount(postId, 1);
      }
      rethrow;
    }
  }
}

final postCommentsProvider =
    AsyncNotifierProvider.family<PostCommentsNotifier, CommentsState, String>(
      PostCommentsNotifier.new,
    );
