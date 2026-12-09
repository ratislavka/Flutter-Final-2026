enum TripStatus {
  planned('planned', 'Planned'),
  booked('booked', 'Booked'),
  completed('completed', 'Completed');

  final String value;
  final String label;

  const TripStatus(this.value, this.label);

  static TripStatus fromJson(Object? raw) {
    if (raw is! String) {
      throw const FormatException('status');
    }
    for (final item in values) {
      if (item.value == raw) {
        return item;
      }
    }
    throw FormatException('status: $raw');
  }
}
