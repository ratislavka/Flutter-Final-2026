import 'package:travelapp/features/collection/models/trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> getAll();
  Future<Trip> getById(String id);
  Future<Trip> create(Trip trip);
  Future<Trip> update(Trip trip);
  Future<void> delete(String id);
}
