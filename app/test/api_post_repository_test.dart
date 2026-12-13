import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:immuno/core/network/api_client.dart';
import 'package:immuno/core/network/api_exception.dart';
import 'package:immuno/core/network/token_storage.dart';
import 'package:immuno/data/models/post.dart';
import 'package:immuno/data/models/room.dart';
import 'package:immuno/data/models/user.dart';
import 'package:immuno/data/repositories/api_post_repository.dart';
import 'package:immuno/providers/posts_provider.dart';
import 'package:immuno/providers/repository_providers.dart';

class _FakeTokenStorage implements TokenStorage {
  String? _token = 'fake-jwt-token';

  @override
  Future<void> deleteToken() async {
    _token = null;
  }

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }
}

typedef _RequestHandler =
    ResponseBody Function(RequestOptions options, dynamic decodedBody);

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this.onRequest);

  final _RequestHandler onRequest;
  final List<RequestOptions> requests = <RequestOptions>[];
  final List<dynamic> decodedBodies = <dynamic>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    dynamic decodedBody;
    if (requestStream != null) {
      final List<int> bytes = <int>[];
      await for (final Uint8List chunk in requestStream) {
        bytes.addAll(chunk);
      }
      if (bytes.isNotEmpty) {
        decodedBody = jsonDecode(utf8.decode(bytes));
      }
    } else if (options.data != null) {
      decodedBody = options.data;
    }

    requests.add(options);
    decodedBodies.add(decodedBody);
    return onRequest(options, decodedBody);
  }
}

ResponseBody _jsonResponse(
  Map<String, dynamic> body, {
  int statusCode = 200,
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

Map<String, dynamic> _samplePostJson({
  String id = 'post-1',
  bool isAnonymous = false,
  Map<String, dynamic>? author,
  int hugCount = 2,
  List<String> myReactions = const <String>[],
}) {
  return <String, dynamic>{
    'id': id,
    'kind': 'DIDENGAR',
    'content': 'Hari ini lumayan lelah, butuh didengar #lupus',
    'isAnonymous': isAnonymous,
    'isPinned': false,
    'isOwnPost': false,
    'createdAt': '2026-12-14T08:00:00.000Z',
    'author': isAnonymous
        ? null
        : (author ??
            <String, dynamic>{
              'id': 'user-1',
              'username': 'mentari_pagi',
              'avatarUrl': null,
            }),
    'room': <String, dynamic>{
      'id': 'room-lupus',
      'name': 'Lupus',
      'slug': 'lupus',
    },
    'media': <dynamic>[],
    'tags': <String>['lupus'],
    'reactionCounts': <String, int>{
      'PELUK': hugCount,
      'SEMANGAT': 1,
    },
    'myReactions': myReactions,
    'commentCount': 3,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('GET /posts maps author: null as anonymous and forwards cursor', () async {
    final _StubHttpClientAdapter adapter = _StubHttpClientAdapter((
      RequestOptions options,
      dynamic _,
    ) {
      final String? cursor = options.queryParameters['cursor'] as String?;
      if (cursor == null) {
        return _jsonResponse(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'posts': <Map<String, dynamic>>[
              _samplePostJson(id: 'p1', isAnonymous: true),
            ],
            'nextCursor': 'cursor-2',
          },
          'message': 'OK',
        });
      }
      return _jsonResponse(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'posts': <Map<String, dynamic>>[
            _samplePostJson(id: 'p2', isAnonymous: false),
          ],
          'nextCursor': null,
        },
        'message': 'OK',
      });
    });

    final ApiClient client = ApiClient(
      tokenStorage: _FakeTokenStorage(),
      httpClientAdapter: adapter,
      baseUrl: 'http://localhost:3000/api/v1',
    );
    final ApiPostRepository repo = ApiPostRepository(apiClient: client);

    final page1 = await repo.getFeedPage(
      viewerId: 'u_1',
      scope: 'for_you',
      joinedRoomIds: const <String>['room-lupus'],
      friendIds: const <String>[],
    );
    expect(page1.items, hasLength(1));
    expect(page1.items.first.isAnonymous, isTrue);
    expect(page1.items.first.authorUsername, 'Anonim');
    expect(page1.items.first.authorId, isEmpty);
    expect(page1.hasMore, isTrue);
    expect(page1.nextCursor, 'cursor-2');

    final page2 = await repo.getFeedPage(
      viewerId: 'u_1',
      scope: 'for_you',
      joinedRoomIds: const <String>['room-lupus'],
      friendIds: const <String>[],
      cursor: page1.nextCursor,
    );
    expect(adapter.requests[1].queryParameters['cursor'], 'cursor-2');
    expect(page2.items, hasLength(1));
    expect(page2.items.first.isAnonymous, isFalse);
    expect(page2.items.first.authorUsername, 'mentari_pagi');
    expect(page2.hasMore, isFalse);
    expect(page2.nextCursor, isNull);
  });

  test('GET /posts/:id returns null on 404', () async {
    final _StubHttpClientAdapter adapter = _StubHttpClientAdapter((
      RequestOptions _,
      dynamic _,
    ) {
      return _jsonResponse(
        <String, dynamic>{
          'success': false,
          'message': 'Postingan tidak ditemukan.',
          'errors': <dynamic>[],
        },
        statusCode: 404,
      );
    });

    final ApiClient client = ApiClient(
      tokenStorage: _FakeTokenStorage(),
      httpClientAdapter: adapter,
      baseUrl: 'http://localhost:3000/api/v1',
    );
    final ApiPostRepository repo = ApiPostRepository(apiClient: client);

    final Post? post = await repo.getPostById(
      'tidak-ada',
      viewerId: 'u_1',
      friendIds: const <String>[],
    );
    expect(post, isNull);
  });

  test('POST /posts sends text, room, kind, isAnonymous without media', () async {
    final _StubHttpClientAdapter adapter = _StubHttpClientAdapter((
      RequestOptions options,
      dynamic _,
    ) {
      return _jsonResponse(
        <String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'post': _samplePostJson(id: 'new-1', isAnonymous: true),
          },
          'message': 'Postingan dibuat.',
        },
        statusCode: 201,
      );
    });

    final ApiClient client = ApiClient(
      tokenStorage: _FakeTokenStorage(),
      httpClientAdapter: adapter,
      baseUrl: 'http://localhost:3000/api/v1',
    );
    final ApiPostRepository repo = ApiPostRepository(apiClient: client);

    const User author = User(
      id: 'u_1',
      email: 'kupu@immuno.demo',
      username: 'kupu_ungu',
    );
    const Room room = Room(
      id: 'room-lupus',
      name: 'Lupus',
      slug: 'lupus',
      description: 'Ruang Lupus',
      category: RoomCategory.kondisi,
    );

    final Post created = await repo.createPost(
      author: author,
      room: room,
      kind: PostKind.didengar,
      content: 'Cerita baru #lupus',
      isAnonymous: true,
    );

    expect(created.id, 'new-1');
    expect(created.isAnonymous, isTrue);
    final Map<String, dynamic> sent =
        adapter.decodedBodies.single as Map<String, dynamic>;
    expect(sent['roomId'], 'room-lupus');
    expect(sent['kind'], 'DIDENGAR');
    expect(sent['content'], 'Cerita baru #lupus');
    expect(sent['isAnonymous'], isTrue);
    expect(sent.containsKey('media'), isFalse);
  });

  test('FeedNotifier rolls back optimistic hug reaction on API failure', () async {
    final _StubHttpClientAdapter adapter = _StubHttpClientAdapter((
      RequestOptions options,
      dynamic _,
    ) {
      if (options.method == 'GET' && options.path == '/auth/me') {
        return _jsonResponse(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'user': <String, dynamic>{
              'id': 'u_1',
              'email': 'kupu@immuno.demo',
              'username': 'kupu_ungu',
              'joinedRoomIds': <String>['room-lupus'],
            },
          },
        });
      }
      if (options.method == 'GET' && options.path == '/rooms') {
        return _jsonResponse(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{'rooms': <dynamic>[]},
        });
      }
      if (options.method == 'GET' && options.path == '/posts') {
        return _jsonResponse(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'posts': <Map<String, dynamic>>[
              _samplePostJson(
                id: 'p-react',
                hugCount: 4,
                myReactions: const <String>[],
              ),
            ],
            'nextCursor': null,
          },
          'message': 'OK',
        });
      }
      if (options.method == 'PUT' && options.path == '/posts/p-react/reaction') {
        return _jsonResponse(
          <String, dynamic>{
            'success': false,
            'message': 'Gagal menyimpan reaksi.',
            'errors': <dynamic>[],
          },
          statusCode: 500,
        );
      }
      return _jsonResponse(<String, dynamic>{'success': true, 'data': <String, dynamic>{}});
    });

    final _FakeTokenStorage tokenStorage = _FakeTokenStorage();
    final ApiClient client = ApiClient(
      tokenStorage: tokenStorage,
      httpClientAdapter: adapter,
      baseUrl: 'http://localhost:3000/api/v1',
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        useMockApiProvider.overrideWithValue(false),
        tokenStorageProvider.overrideWithValue(tokenStorage),
        apiClientProvider.overrideWithValue(client),
      ],
    );
    addTearDown(container.dispose);
    final ProviderSubscription<AsyncValue<FeedState>> sub = container.listen(
      feedProvider,
      (AsyncValue<FeedState>? prev, AsyncValue<FeedState> next) {},
    );
    addTearDown(sub.close);

    final FeedState initial = await container.read(feedProvider.future);
    expect(initial.items.single.hugCount, 4);
    expect(initial.items.single.hasHugged, isFalse);

    await expectLater(
      container.read(feedProvider.notifier).toggleHug('p-react'),
      throwsA(isA<ApiException>()),
    );

    final FeedState afterRollback = container.read(feedProvider).requireValue;
    expect(afterRollback.items.single.hugCount, 4);
    expect(afterRollback.items.single.hasHugged, isFalse);
  });
}
