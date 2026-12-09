import 'package:travelapp/features/collection/models/trip.dart';

/// Contract for CRUD access to the user's saved travel trips.
abstract interface class TripRepository {
  /// Fetches all trips from the collection backend.
  Future<List<Trip>> getAll();

  /// Fetches a single trip by its [id].
  Future<Trip> getById(String id);

  /// Creates a new [trip] on the server and returns the persisted record.
  Future<Trip> create(Trip trip);

  /// Updates an existing [trip] on the server and returns the updated record.
  Future<Trip> update(Trip trip);

  /// Deletes the trip with [id] from the server.
  Future<void> delete(String id);
}
