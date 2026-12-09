import 'package:material_ui/material_ui.dart';
import 'package:travelapp/features/catalogue/models/country.dart';

class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.country, required this.onTap});

  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _flag(context),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name.common,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${country.capital.firstOrNull ?? 'No capital'} · ${country.region}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );

  Widget _flag(BuildContext context) {
    final imageUrl = country.flags.png;
    if (imageUrl == null || imageUrl.isEmpty) {
      return const SizedBox(
        width: 72,
        height: 48,
        child: Center(child: Icon(Icons.flag_outlined)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        imageUrl,
        width: 72,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox(
          width: 72,
          height: 48,
          child: Icon(Icons.flag_outlined),
        ),
      ),
    );
  }
}
