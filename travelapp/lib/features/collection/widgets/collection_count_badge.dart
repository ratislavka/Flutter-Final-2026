import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

class CollectionCountBadge extends StatelessWidget {
  final Widget child;

  const CollectionCountBadge({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Only rebuild this badge when the trip count changes.
    final count = context.select<CollectionNotifier, int>(
      (n) => n.items.length,
    );
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: child,
    );
  }
}
