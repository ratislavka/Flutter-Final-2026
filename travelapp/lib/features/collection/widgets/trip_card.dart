import 'package:material_ui/material_ui.dart';
import 'package:travelapp/features/collection/models/trip.dart';

/// Card summary row representing a single saved [Trip] in the collection list.
class TripCard extends StatelessWidget {
  /// The trip displayed by this card.
  final Trip trip;

  /// Whether a delete request for this trip is currently in flight.
  final bool deleting;

  /// Invoked when the user taps the card to inspect trip details.
  final VoidCallback onTap;

  /// Invoked when the user selects Edit from the card menu.
  final VoidCallback onEdit;

  /// Invoked when the user selects Delete from the card menu.
  final VoidCallback onDelete;

  /// Creates a [TripCard].
  const TripCard({
    super.key,
    required this.trip,
    required this.deleting,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: deleting ? null : onTap,
        title: Text(trip.country),
        subtitle: Text(_subtitleText()),
        trailing: deleting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : _buildMenu(),
      ),
    );
  }

  String _subtitleText() {
    final start = _formatDate(trip.startDate);
    final end = _formatDate(trip.endDate);
    return '$start – $end · ${trip.durationDays}d · \$${trip.budget.toStringAsFixed(0)} · ${trip.status.label}';
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Widget _buildMenu() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'edit') {
          onEdit();
        } else if (value == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (context) => const <PopupMenuEntry<String>>[
        PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
        PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
      ],
    );
  }
}
