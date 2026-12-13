import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/models.dart';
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
}

final postDetailProvider =
    AsyncNotifierProvider.family<PostDetailNotifier, Post?, String>(
      PostDetailNotifier.new,
    );

class PostCommentsNotifier extends AsyncNotifier<List<Comment>> {
  PostCommentsNotifier(this.postId);

  final String postId;

  @override
  Future<List<Comment>> build() async {
    return ref.read(postRepositoryProvider).getComments(postId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Comment>>();
    state = await AsyncValue.guard(() => build());
  }

  Future<void> addComment({
    required CommentKind kind,
    required String content,
  }) async {
    final User author = ref.read(sessionProvider).value ??
        const User(id: 'u_kupu', email: '', username: 'kupu_ungu');
    final Comment created = await ref.read(postRepositoryProvider).addComment(
          postId: postId,
          author: author,
          kind: kind,
          content: content,
        );
    final List<Comment> current = state.value ?? const <Comment>[];
    state = AsyncData<List<Comment>>(<Comment>[...current, created]);
    ref.invalidate(postDetailProvider(postId));
    ref.invalidate(feedProvider);
  }

  Future<void> toggleLike(String commentId) async {
    final Comment updated =
        await ref.read(postRepositoryProvider).toggleCommentLike(commentId);
    final List<Comment>? current = state.value;
    if (current != null) {
      state = AsyncData<List<Comment>>(
        current
            .map((Comment c) => c.id == commentId ? updated : c)
            .toList(growable: false),
      );
    }
  }

  Future<void> deleteComment(String commentId) async {
    final String viewerId = ref.read(sessionProvider).value?.id ?? 'u_kupu';
    await ref
        .read(postRepositoryProvider)
        .deleteComment(commentId: commentId, viewerId: viewerId);
    final List<Comment>? current = state.value;
    if (current != null) {
      state = AsyncData<List<Comment>>(
        current
            .where((Comment c) => c.id != commentId)
            .toList(growable: false),
      );
    }
    ref.invalidate(postDetailProvider(postId));
    ref.invalidate(feedProvider);
  }
}

final postCommentsProvider =
    AsyncNotifierProvider.family<PostCommentsNotifier, List<Comment>, String>(
      PostCommentsNotifier.new,
    );
