/// Planning lifecycle status for a saved travel trip.
enum TripStatus {
  planned('planned', 'Planned'),
  booked('booked', 'Booked'),
  completed('completed', 'Completed');

  /// Serialized JSON key.
  final String wireValue;

  /// Human-readable label shown in the UI.
  final String label;

  const TripStatus(this.wireValue, this.label);

  /// Parses a JSON value into a [TripStatus], throwing [FormatException] if invalid.
  static TripStatus fromJson(Object? raw) {
    if (raw is! String) {
      throw const FormatException('field "status": expected String');
    }
    for (final status in values) {
      if (status.wireValue == raw) {
        return status;
      }
    }
    throw FormatException('field "status": unknown status "$raw"');
  }
}
