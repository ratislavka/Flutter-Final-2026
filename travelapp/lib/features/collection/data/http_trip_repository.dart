import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';

/// HTTP-backed [TripRepository] communicating with the `/trips` CRUD endpoints.
class HttpTripRepository implements TripRepository {
  static const String _resource = 'trips';

  final ApiClient _client;

  /// Creates an [HttpTripRepository] using the shared [ApiClient].
  const HttpTripRepository(this._client);

  @override
  Future<List<Trip>> getAll() async {
    final decoded = await _client.get('/$_resource');
    if (decoded is! List) {
      throw const BadResponseException('$_resource: expected JSON list');
    }
    return decoded.map(_parseTrip).toList(growable: false);
  }

  @override
  Future<Trip> getById(String id) async {
    final decoded = await _client.get('/$_resource/$id');
    return _parseTrip(decoded);
  }

  @override
  Future<Trip> create(Trip trip) async {
    final decoded = await _client.post(
      '/$_resource',
      body: trip.toJson(),
      expectedStatus: 201,
    );
    return _parseTrip(decoded);
  }

  @override
  Future<Trip> update(Trip trip) async {
    final decoded = await _client.put(
      '/$_resource/${trip.id}',
      body: trip.toJson(),
    );
    return _parseTrip(decoded);
  }

  @override
  Future<void> delete(String id) async {
    await _client.delete('/$_resource/$id');
  }

  Trip _parseTrip(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw const BadResponseException('$_resource: expected JSON object');
    }
    try {
      return Trip.fromJson(raw);
    } on FormatException catch (error) {
      throw BadResponseException('$_resource: ${error.message}');
    } on TypeError catch (error) {
      throw BadResponseException('$_resource: invalid field type ($error)');
    }
  }
}
