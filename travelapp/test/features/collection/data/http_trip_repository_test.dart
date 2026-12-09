import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/features/collection/data/http_trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';

class _StubSecureStore extends SecureStore {
  @override
  Future<String?> readToken() async => 'test-token';
}

void main() {
  final sampleTripJson = <String, dynamic>{
    'id': 'trip-1',
    'country': 'Japan',
    'startDate': '2027-04-10T00:00:00.000Z',
    'endDate': '2027-04-20T00:00:00.000Z',
    'budget': 2800,
    'notes': 'Kyoto',
    'rating': 5,
    'status': 'planned',
  };

  HttpTripRepository buildRepo(MockClientHandler handler) {
    final client = ApiClient(
      MockClient(handler),
      host: 'mock.example.com',
      secureStore: _StubSecureStore(),
    );
    return HttpTripRepository(client);
  }

  test(
    'getAll, create (201), update, and delete (204) call expected routes',
    () async {
      final methods = <String>[];
      final repo = buildRepo((request) async {
        methods.add('${request.method} ${request.url.path}');
        if (request.method == 'GET' && request.url.path == '/trips') {
          return http.Response(jsonEncode([sampleTripJson]), 200);
        }
        if (request.method == 'POST' && request.url.path == '/trips') {
          expect(request.headers['content-type'], contains('application/json'));
          return http.Response(jsonEncode(sampleTripJson), 201);
        }
        if (request.method == 'PUT' && request.url.path == '/trips/trip-1') {
          return http.Response(jsonEncode(sampleTripJson), 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/trips/trip-1') {
          return http.Response('', 204);
        }
        return http.Response('Not found', 404);
      });

      final all = await repo.getAll();
      expect(all, hasLength(1));

      final created = await repo.create(
        Trip(
          id: '',
          country: 'Japan',
          startDate: DateTime.utc(2027, 4, 10),
          endDate: DateTime.utc(2027, 4, 20),
          budget: 2800,
          notes: 'Kyoto',
          rating: 5,
          status: TripStatus.planned,
        ),
      );
      expect(created.id, 'trip-1');

      final updated = await repo.update(created);
      expect(updated.country, 'Japan');

      await repo.delete('trip-1');
      expect(methods, <String>[
        'GET /trips',
        'POST /trips',
        'PUT /trips/trip-1',
        'DELETE /trips/trip-1',
      ]);
    },
  );

  test(
    'maps 404, 500, and SocketException to ApiException subclasses',
    () async {
      final notFoundRepo = buildRepo(
        (_) async => http.Response('Missing', 404),
      );
      await expectLater(
        notFoundRepo.getById('missing'),
        throwsA(isA<NotFoundException>()),
      );

      final serverErrorRepo = buildRepo(
        (_) async => http.Response('Internal error', 500),
      );
      await expectLater(
        serverErrorRepo.getAll(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );

      final offlineRepo = buildRepo(
        (_) async => throw const SocketException('No route to host'),
      );
      await expectLater(
        offlineRepo.getAll(),
        throwsA(isA<NoConnectionException>()),
      );
    },
  );

  test(
    'converts invalid JSON field inside fromJson to BadResponseException',
    () async {
      final badJson = Map<String, dynamic>.from(sampleTripJson)
        ..['budget'] = 'bad-budget';
      final repo = buildRepo(
        (_) async => http.Response(jsonEncode([badJson]), 200),
      );

      await expectLater(
        repo.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.message,
            'message',
            allOf(contains('trips'), contains('budget')),
          ),
        ),
      );
    },
  );
}
