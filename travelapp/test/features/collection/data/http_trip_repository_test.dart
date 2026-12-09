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

class _FakeStore extends SecureStore {
  @override
  Future<String?> readToken() async => 'token';
}

void main() {
  final tripJson = <String, dynamic>{
    'id': 'trip-1',
    'country': 'Japan',
    'startDate': '2027-04-10T00:00:00.000Z',
    'endDate': '2027-04-20T00:00:00.000Z',
    'budget': 2800,
    'notes': 'Kyoto',
    'rating': 5,
    'status': 'planned',
  };

  HttpTripRepository repoWith(MockClientHandler handler) {
    final client = ApiClient(
      MockClient(handler),
      host: 'mock.example.com',
      secureStore: _FakeStore(),
    );
    return HttpTripRepository(client);
  }

  test('CRUD calls getAll, create, update, and delete', () async {
    final repo = repoWith((req) async {
      if (req.method == 'GET') {
        return http.Response(jsonEncode([tripJson]), 200);
      }
      if (req.method == 'POST') {
        expect(jsonDecode(req.body), isNot(contains('id')));
        return http.Response(jsonEncode(tripJson), 201);
      }
      if (req.method == 'PUT') return http.Response(jsonEncode(tripJson), 200);
      if (req.method == 'DELETE') return http.Response('', 204);
      return http.Response('', 404);
    });

    expect(await repo.getAll(), hasLength(1));

    final created = await repo.create(
      Trip(
        id: '',
        country: 'Japan',
        startDate: DateTime.utc(2027, 4, 10),
        endDate: DateTime.utc(2027, 4, 20),
        budget: 2800,
        rating: 5,
        status: TripStatus.planned,
      ),
    );
    expect(created.id, 'trip-1');
    await repo.update(created);
    await repo.delete('trip-1');
  });

  test('maps 404, 500, SocketException, and invalid field type', () async {
    await expectLater(
      repoWith((_) async => http.Response('', 404)).getById('x'),
      throwsA(isA<NotFoundException>()),
    );
    await expectLater(
      repoWith((_) async => http.Response('', 500)).getAll(),
      throwsA(isA<ServerException>()),
    );
    await expectLater(
      repoWith((_) async => throw const SocketException('offline')).getAll(),
      throwsA(isA<NoConnectionException>()),
    );

    final bad = Map<String, dynamic>.from(tripJson)..['budget'] = 'wrong';
    await expectLater(
      repoWith((_) async => http.Response(jsonEncode([bad]), 200)).getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('trips'), contains('budget')),
        ),
      ),
    );
  });
}
