import 'package:travelapp/features/collection/models/trip_status.dart';

/// Immutable model representing a user's planned or completed trip.
class Trip {
  static const Object _unset = Object();

  /// Unique identifier assigned by the CRUD backend.
  final String id;

  /// Destination country name.
  final String country;

  /// Inclusive trip start date.
  final DateTime startDate;

  /// Inclusive trip end date.
  final DateTime endDate;

  /// Planned budget in USD.
  final double budget;

  /// Optional personal travel notes.
  final String? notes;

  /// Trip rating from 1 to 5.
  final int rating;

  /// Current booking status of the trip.
  final TripStatus status;

  /// Creates an immutable [Trip].
  const Trip({
    required this.id,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.notes,
    required this.rating,
    required this.status,
  });

  /// Inclusive trip duration in days.
  int get durationDays {
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    final end = DateTime.utc(endDate.year, endDate.month, endDate.day);
    final diff = end.difference(start).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  /// Days remaining until the trip starts (0 if already started or past).
  int daysLeft([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final today = DateTime.utc(ref.year, ref.month, ref.day);
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    final diff = start.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Parses a [Trip] from a JSON map without using null-assertion operators.
  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: _readString(json, 'id'),
      country: _readString(json, 'country'),
      startDate: _readDate(json, 'startDate'),
      endDate: _readDate(json, 'endDate'),
      budget: _readNum(json, 'budget').toDouble(),
      notes: _readNullableString(json, 'notes'),
      rating: _readNum(json, 'rating').toInt(),
      status: TripStatus.fromJson(json['status']),
    );
  }

  /// Serializes this [Trip] to a JSON map that round-trips via [Trip.fromJson].
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'country': country,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
    'status': status.wireValue,
  };

  /// Returns a copy of this [Trip] with the given fields replaced.
  Trip copyWith({
    String? id,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    Object? notes = _unset,
    int? rating,
    TripStatus? status,
  }) {
    return Trip(
      id: id ?? this.id,
      country: country ?? this.country,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
      rating: rating ?? this.rating,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Trip &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          country == other.country &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          budget == other.budget &&
          notes == other.notes &&
          rating == other.rating &&
          status == other.status;

  @override
  int get hashCode => Object.hash(
    id,
    country,
    startDate,
    endDate,
    budget,
    notes,
    rating,
    status,
  );

  static String _readString(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is! String) {
      throw FormatException('field "$field": expected String');
    }
    return value;
  }

  static String? _readNullableString(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw FormatException('field "$field": expected String?');
    }
    return value;
  }

  static num _readNum(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is! num) {
      throw FormatException('field "$field": expected num');
    }
    return value;
  }

  static DateTime _readDate(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is! String) {
      throw FormatException('field "$field": expected ISO-8601 String');
    }
    try {
      return DateTime.parse(value);
    } on FormatException {
      throw FormatException('field "$field": invalid date "$value"');
    }
  }
}
