import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

/// Displays the saved trip count in a navigation destination or header.
class CollectionCountBadge extends StatelessWidget {
  /// Child icon wrapped by the count badge.
  final Widget child;

  /// Creates a [CollectionCountBadge] around [child].
  const CollectionCountBadge({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Use select so this badge only rebuilds when the number of trips changes,
    // not when loading, error, or individual trip fields update.
    final count = context.select<CollectionNotifier, int>(
      (notifier) => notifier.items.length,
    );

    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: child,
    );
  }
}
