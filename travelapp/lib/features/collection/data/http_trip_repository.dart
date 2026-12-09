import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';

class HttpTripRepository implements TripRepository {
  final ApiClient _client;

  const HttpTripRepository(this._client);

  @override
  Future<List<Trip>> getAll() async {
    final data = await _client.get('/trips');
    if (data is! List) {
      throw const BadResponseException('trips: expected list');
    }
    return data.map(_parseTrip).toList();
  }

  @override
  Future<Trip> getById(String id) async {
    final data = await _client.get('/trips/$id');
    return _parseTrip(data);
  }

  @override
  Future<Trip> create(Trip trip) async {
    final body = trip.toJson()..remove('id');
    final data = await _client.post('/trips', body: body, expectedStatus: 201);
    return _parseTrip(data);
  }

  @override
  Future<Trip> update(Trip trip) async {
    final data = await _client.put('/trips/${trip.id}', body: trip.toJson());
    return _parseTrip(data);
  }

  @override
  Future<void> delete(String id) async {
    await _client.delete('/trips/$id');
  }

  Trip _parseTrip(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw const BadResponseException('trips: expected object');
    }
    try {
      return Trip.fromJson(raw);
    } on FormatException catch (e) {
      throw BadResponseException('trips.${e.message}');
    } on TypeError catch (e) {
      throw BadResponseException('trips: $e');
    }
  }
}
