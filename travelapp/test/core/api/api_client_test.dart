import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/secure_store.dart';

class _MemoryStore extends SecureStore {
  _MemoryStore(this.token);

  final String? token;

  @override
  Future<String?> readToken() async => token;
}

void main() {
  test('adds the secure token as a Bearer authorization header', () async {
    final client = ApiClient(
      MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer test-token');
        expect(request.url.host, 'example.test');
        return http.Response('{"ok":true}', 200);
      }),
      secureStore: _MemoryStore('test-token'),
      host: 'example.test',
    );

    expect(await client.get('/resource'), {'ok': true});
  });

  test('joins a base path and omits the local token when disabled', () async {
    final client = ApiClient(
      MockClient((request) async {
        expect(request.url.path, '/api/v1/trips');
        expect(request.headers.containsKey('authorization'), isFalse);
        return http.Response('[]', 200);
      }),
      secureStore: _MemoryStore('local-session-token'),
      host: 'example.test',
      basePath: '/api/v1/',
      includeBearerToken: false,
    );

    expect(await client.get('/trips'), isEmpty);
  });

  test('sends an explicitly configured API key as a Bearer token', () async {
    final client = ApiClient(
      MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer api-key');
        return http.Response('[]', 200);
      }),
      secureStore: _MemoryStore('local-session-token'),
      host: 'api.example.test',
      includeBearerToken: false,
      authorizationToken: 'api-key',
    );

    expect(await client.get('/countries'), isEmpty);
  });

  test('maps 404 and 500 responses to typed exceptions', () async {
    final notFound = ApiClient(
      MockClient((request) async => http.Response('', 404)),
      secureStore: _MemoryStore(null),
      host: 'example.test',
    );
    final serverError = ApiClient(
      MockClient((request) async => http.Response('', 503)),
      secureStore: _MemoryStore(null),
      host: 'example.test',
    );

    await expectLater(
      notFound.get('/missing'),
      throwsA(isA<NotFoundException>()),
    );
    await expectLater(
      serverError.get('/down'),
      throwsA(
        isA<ServerException>().having(
          (error) => error.statusCode,
          'status',
          503,
        ),
      ),
    );
  });

  test(
    'maps SocketException and request timeout to NoConnectionException',
    () async {
      final offline = ApiClient(
        MockClient((request) async => throw const SocketException('offline')),
        secureStore: _MemoryStore(null),
        host: 'example.test',
      );
      final timedOut = ApiClient(
        MockClient((request) => Completer<http.Response>().future),
        secureStore: _MemoryStore(null),
        host: 'example.test',
        timeout: const Duration(milliseconds: 5),
      );

      await expectLater(
        offline.get('/resource'),
        throwsA(isA<NoConnectionException>()),
      );
      await expectLater(
        timedOut.get('/resource'),
        throwsA(isA<NoConnectionException>()),
      );
    },
  );

  test('sends JSON content and accepts a 204 delete', () async {
    final client = ApiClient(
      MockClient((request) async {
        if (request.method == 'POST') {
          expect(request.headers['content-type'], 'application/json');
          expect(jsonDecode(request.body), {'name': 'item'});
          return http.Response('{"id":"1"}', 201);
        }
        return http.Response('', 204);
      }),
      secureStore: _MemoryStore(null),
      host: 'example.test',
    );

    expect(await client.post('/items', body: {'name': 'item'}), {'id': '1'});
    await client.delete('/items/1');
  });
}
