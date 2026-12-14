import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:immuno/core/network/api_client.dart';
import 'package:immuno/core/network/api_exception.dart';
import 'package:immuno/core/network/token_storage.dart';
import 'package:immuno/data/models/models.dart';
import 'package:immuno/data/repositories/api_comment_repository.dart';
import 'package:immuno/data/repositories/comment_repository.dart';
import 'package:immuno/providers/post_detail_provider.dart';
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

Map<String, dynamic> _sampleCommentJson({
  String id = 'c-1',
  String postId = 'p-1',
  String kind = 'DUKUNGAN',
  String content = 'Semangat terus ya!',
  bool isAnonymous = false,
  bool isOwnComment = false,
}) {
  return <String, dynamic>{
    'id': id,
    'postId': postId,
    'kind': kind,
    'content': content,
    'isAnonymous': isAnonymous,
    'isOwnComment': isOwnComment,
    'author': isAnonymous
        ? null
        : <String, dynamic>{
            'id': 'u-2',
            'username': 'rembulan',
            'avatarUrl': null,
          },
    'createdAt': '2026-12-14T09:00:00.000Z',
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('GET /posts/:id/comments maps author: null as anonymous and forwards cursor', () async {
    final _StubHttpClientAdapter adapter = _StubHttpClientAdapter((
      RequestOptions options,
      dynamic _,
    ) {
      final String? cursor = options.queryParameters['cursor'] as String?;
      if (cursor == null) {
        return _jsonResponse(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'comments': <Map<String, dynamic>>[
              _sampleCommentJson(
                id: 'c-1',
                isAnonymous: true,
                isOwnComment: true,
              ),
            ],
            'nextCursor': 'cur-2',
          },
          'message': 'OK',
        });
      }
      return _jsonResponse(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'comments': <Map<String, dynamic>>[
            _sampleCommentJson(
              id: 'c-2',
              kind: 'SARAN',
              isAnonymous: false,
              isOwnComment: false,
            ),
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
    final ApiCommentRepository repo = ApiCommentRepository(apiClient: client);

    final CommentPage page1 = await repo.getCommentsPage('p-1');
    expect(page1.items, hasLength(1));
    expect(page1.items.first.isAnonymous, isTrue);
    expect(page1.items.first.isOwnComment, isTrue);
    expect(page1.items.first.authorUsername, 'Anonim');
    expect(page1.items.first.authorId, isEmpty);
    expect(page1.hasMore, isTrue);
    expect(page1.nextCursor, 'cur-2');

    final CommentPage page2 = await repo.getCommentsPage(
      'p-1',
      cursor: page1.nextCursor,
    );
    expect(adapter.requests[1].queryParameters['cursor'], 'cur-2');
    expect(page2.items.single.kind, CommentKind.saran);
    expect(page2.items.single.authorUsername, 'rembulan');
    expect(page2.hasMore, isFalse);
  });

  test('POST /posts/:id/comments sends kind/content and surfaces 400 message', () async {
    final _StubHttpClientAdapter adapter = _StubHttpClientAdapter((
      RequestOptions _,
      dynamic decodedBody,
    ) {
      final Map<String, dynamic> body = decodedBody as Map<String, dynamic>;
      if (body['kind'] == 'SARAN') {
        return _jsonResponse(
          <String, dynamic>{
            'success': false,
            'message':
                'Postingan "Butuh Didengar" hanya menerima komentar dukungan, bukan saran.',
            'errors': <dynamic>[],
          },
          statusCode: 400,
        );
      }
      return _jsonResponse(
        <String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'comment': _sampleCommentJson(
              id: 'c-new',
              kind: 'DUKUNGAN',
              content: 'Peluk hangat!',
              isOwnComment: true,
            ),
          },
          'message': 'Komentar berhasil dikirim.',
        },
        statusCode: 201,
      );
    });

    final ApiClient client = ApiClient(
      tokenStorage: _FakeTokenStorage(),
      httpClientAdapter: adapter,
      baseUrl: 'http://localhost:3000/api/v1',
    );
    final ApiCommentRepository repo = ApiCommentRepository(apiClient: client);
    const User author = User(
      id: 'u_1',
      email: 'kupu@immuno.demo',
      username: 'kupu_ungu',
    );

    await expectLater(
      repo.addComment(
        postId: 'p-didengar',
        author: author,
        kind: CommentKind.saran,
        content: 'Coba cara ini',
      ),
      throwsA(
        isA<ApiException>().having(
          (ApiException e) => e.message,
          'message',
          contains('hanya menerima komentar dukungan'),
        ),
      ),
    );

    final Comment created = await repo.addComment(
      postId: 'p-didengar',
      author: author,
      kind: CommentKind.dukungan,
      content: 'Peluk hangat!',
    );
    expect(created.id, 'c-new');
    expect(created.kind, CommentKind.dukungan);
    expect(created.isOwnComment, isTrue);
  });

  test('PostCommentsNotifier rolls back deleteComment on API failure', () async {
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
              'joinedRoomIds': <String>[],
            },
          },
        });
      }
      if (options.method == 'GET' && options.path == '/posts/p-1/comments') {
        return _jsonResponse(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'comments': <Map<String, dynamic>>[
              _sampleCommentJson(id: 'c-del', isOwnComment: true),
            ],
            'nextCursor': null,
          },
        });
      }
      if (options.method == 'DELETE' && options.path == '/comments/c-del') {
        return _jsonResponse(
          <String, dynamic>{
            'success': false,
            'message': 'Gagal menghapus komentar.',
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

    final ProviderSubscription<AsyncValue<CommentsState>> sub = container.listen(
      postCommentsProvider('p-1'),
      (AsyncValue<CommentsState>? _, AsyncValue<CommentsState> _) {},
    );
    addTearDown(sub.close);

    final CommentsState initial =
        await container.read(postCommentsProvider('p-1').future);
    expect(initial.items, hasLength(1));

    await expectLater(
      container.read(postCommentsProvider('p-1').notifier).deleteComment('c-del'),
      throwsA(isA<ApiException>()),
    );

    final CommentsState afterRollback =
        container.read(postCommentsProvider('p-1')).requireValue;
    expect(afterRollback.items, hasLength(1));
    expect(afterRollback.items.single.id, 'c-del');
  });
}
