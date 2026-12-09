import 'package:travelapp/features/collection/models/trip_status.dart';

class Trip {
  final String id;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? notes;
  final int rating;
  final TripStatus status;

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

  int get durationDays {
    final days = endDate.difference(startDate).inDays + 1;
    return days < 1 ? 1 : days;
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final country = json['country'];
    final startRaw = json['startDate'];
    final endRaw = json['endDate'];
    final budget = json['budget'];
    final notes = json['notes'];
    final rating = json['rating'];

    if (id is! String) throw const FormatException('id');
    if (country is! String) throw const FormatException('country');
    if (startRaw is! String) throw const FormatException('startDate');
    if (endRaw is! String) throw const FormatException('endDate');
    if (budget is! num) throw const FormatException('budget');
    if (notes != null && notes is! String) throw const FormatException('notes');
    if (rating is! num) throw const FormatException('rating');

    return Trip(
      id: id,
      country: country,
      startDate: DateTime.parse(startRaw),
      endDate: DateTime.parse(endRaw),
      budget: budget.toDouble(),
      notes: notes,
      rating: rating.toInt(),
      status: TripStatus.fromJson(json['status']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'country': country,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
    'status': status.value,
  };

  Trip copyWith({
    String? id,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
    TripStatus? status,
  }) {
    return Trip(
      id: id ?? this.id,
      country: country ?? this.country,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Trip &&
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
}
