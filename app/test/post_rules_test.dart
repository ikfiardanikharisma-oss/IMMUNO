import 'package:flutter_test/flutter_test.dart';

import 'package:immuno/core/utils/app_exception.dart';
import 'package:immuno/data/mock/mock_data.dart';
import 'package:immuno/data/models/models.dart';
import 'package:immuno/data/repositories/mock_post_repository.dart';

void main() {
  setUp(() {
    MockSimulationConfig.simulatedDelay = Duration.zero;
    MockSimulationConfig.forceError = false;
    MockSimulationConfig.forceEmpty = false;
  });

  test('D-01: anonymous post hides author identity from other viewers', () async {
    final MockPostRepository repo = MockPostRepository();

    final Post? otherAnon = await repo.getPostById(
      'p_9', // milik u_lintang, isAnonymous: true
      viewerId: 'u_kupu',
      friendIds: const <String>['u_lintang'],
    );
    expect(otherAnon, isNotNull);
    expect(otherAnon!.isAnonymous, isTrue);
    expect(otherAnon.authorId, isEmpty);
    expect(otherAnon.authorUsername, 'Anonim');
    expect(otherAnon.authorAvatarUrl, isNull);
    expect(otherAnon.isOwnPost, isFalse);

    final Post? ownAnon = await repo.getPostById(
      'p_4', // milik u_kupu, isAnonymous: true
      viewerId: 'u_kupu',
      friendIds: const <String>[],
    );
    expect(ownAnon, isNotNull);
    expect(ownAnon!.isAnonymous, isTrue);
    expect(ownAnon.isOwnPost, isTrue);
    expect(ownAnon.authorId, isEmpty);
    expect(ownAnon.authorUsername, 'Anonim');
  });

  test('D-02: private account posts are hidden from non-friends in feed and search', () async {
    final MockPostRepository repo = MockPostRepository();

    final List<Post> nonFriendFeed = await repo.getFeed(
      viewerId: 'u_kupu',
      scope: 'rooms',
      joinedRoomIds: const <String>['r_lupus'],
      friendIds: const <String>[],
    );
    expect(nonFriendFeed.any((Post p) => p.id == 'p_17_private'), isFalse);

    final List<Post> nonFriendSearch = await repo.searchPosts(
      'privat',
      viewerId: 'u_kupu',
      friendIds: const <String>[],
    );
    expect(nonFriendSearch.any((Post p) => p.id == 'p_17_private'), isFalse);

    final List<Post> friendFeed = await repo.getFeed(
      viewerId: 'u_kupu',
      scope: 'rooms',
      joinedRoomIds: const <String>['r_lupus'],
      friendIds: const <String>['u_embun'],
    );
    expect(friendFeed.any((Post p) => p.id == 'p_17_private'), isTrue);
  });

  test('D-04: SARAN comment is rejected on DIDENGAR post while DUKUNGAN succeeds', () async {
    final MockPostRepository repo = MockPostRepository();
    const User author = MockUsersData.demoUser;

    expect(
      () => repo.addComment(
        postId: 'p_2', // DIDENGAR
        author: author,
        kind: CommentKind.saran,
        content: 'Coba lakukan ini ya',
      ),
      throwsA(isA<AppException>()),
    );

    final Comment created = await repo.addComment(
      postId: 'p_2',
      author: author,
      kind: CommentKind.dukungan,
      content: 'Semangat terus ya!',
    );
    expect(created.kind, CommentKind.dukungan);
    expect(created.content, 'Semangat terus ya!');
  });
}
