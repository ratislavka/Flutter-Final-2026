import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/env.dart';
import 'package:travelapp/core/storage/secure_store.dart';

class ApiClient {
  factory ApiClient.forHost({
    required SecureStore secureStore,
    String? host,
    String basePath = '',
    bool includeBearerToken = true,
    String? authorizationToken,
    Duration timeout = const Duration(seconds: 10),
  }) => ApiClient(
    http.Client(),
    secureStore: secureStore,
    host: host,
    basePath: basePath,
    includeBearerToken: includeBearerToken,
    authorizationToken: authorizationToken,
    timeout: timeout,
  );

  const ApiClient(
    this._client, {
    required SecureStore secureStore,
    String? host,
    this.basePath = '',
    this.includeBearerToken = true,
    this.authorizationToken,
    this.timeout = const Duration(seconds: 10),
  }) : _store = secureStore,
       host = host ?? Env.catalogueHost;

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final String basePath;
  final bool includeBearerToken;
  final String? authorizationToken;
  final Duration timeout;

  Future<dynamic> get(String path, {Map<String, String>? queryParameters}) =>
      _request('GET', path, queryParameters: queryParameters);

  Future<dynamic> post(
    String path, {
    required Map<String, dynamic> body,
    int expectedStatus = 201,
  }) => _request('POST', path, body: body, expectedStatus: expectedStatus);

  Future<dynamic> put(
    String path, {
    required Map<String, dynamic> body,
    int expectedStatus = 200,
  }) => _request('PUT', path, body: body, expectedStatus: expectedStatus);

  Future<void> delete(String path) async {
    await _request('DELETE', path, allowedStatuses: const {200, 204});
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
    int? expectedStatus,
    Set<int>? allowedStatuses,
  }) async {
    final requestPath = [basePath, path]
        .map((segment) => segment.replaceAll(RegExp(r'^/+|/+$'), ''))
        .where((segment) => segment.isNotEmpty)
        .join('/');
    final uri = Uri.https(host, requestPath, queryParameters);
    final headers = <String, String>{'Accept': 'application/json'};
    if (authorizationToken case final token? when token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    } else if (includeBearerToken) {
      final token = await _store.readToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }

    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      response = await _send(method, uri, headers, body);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } finally {
      watch.stop();
    }

    _log(method, uri, response.statusCode, watch.elapsed);
    _check(response);

    if (expectedStatus != null && response.statusCode != expectedStatus) {
      throw BadResponseException(
        '$method $path: expected HTTP $expectedStatus, got ${response.statusCode}.',
      );
    }
    if (allowedStatuses != null &&
        !allowedStatuses.contains(response.statusCode)) {
      throw BadResponseException(
        '$method $path: expected HTTP ${allowedStatuses.join(' or ')}, '
        'got ${response.statusCode}.',
      );
    }
    if (response.body.isEmpty) return null;

    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw BadResponseException('$method $path: ${error.message}');
    }
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) {
    final encodedBody = body == null ? null : jsonEncode(body);
    final request = switch (method) {
      'GET' => _client.get(uri, headers: headers),
      'POST' => _client.post(uri, headers: headers, body: encodedBody),
      'PUT' => _client.put(uri, headers: headers, body: encodedBody),
      'DELETE' => _client.delete(uri, headers: headers),
      _ => throw ArgumentError.value(
        method,
        'method',
        'Unsupported HTTP method',
      ),
    };
    return request.timeout(timeout);
  }

  void _check(http.Response response) {
    final status = response.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) {
      throw ClientException(status, 'The request was rejected by the server.');
    }
  }

  void _log(String method, Uri uri, int status, Duration elapsed) {
    if (!kDebugMode) return;
    developer.log(
      '$method ${uri.path} $status ${elapsed.inMilliseconds}ms',
      name: 'api',
    );
  }
}
