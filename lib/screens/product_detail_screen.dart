import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../widgets/favourites_badge.dart';

// Detail screen. The selected item comes in through the constructor.
// When it closes it gives back a bool to the list screen:
//   true  = the item was deleted
//   false = nothing changed
class ProductDetailScreen extends StatelessWidget {
  final CatalogItem item;

  // VERSION 1 (lifted state): favourites + callback from the parent
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  const ProductDetailScreen({
    super.key,
    required this.item,
    required this.favourites,
    required this.onToggleFavourite,
  });

  Future<void> _confirmDelete(BuildContext context) async {
    // showDialog also returns a value: what we pass to Navigator.pop
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Delete this item?'),
        content: Text('${item.name} will be removed from the shop list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    // Yes -> close the detail screen and give "true" back to the list.
    // Cancel -> stay here, nothing happens.
    if (confirmed == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isFavourite = favourites.contains(item);

    return Scaffold(
      appBar: AppBar(
        // going back without deleting gives "false" to the list
        leading: BackButton(onPressed: () => Navigator.pop(context, false)),
        title: Text(item.name),
        actions: [FavouritesBadge(count: favourites.length)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, size: 72, color: colors.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: 20),
          Text(item.name,
              textAlign: TextAlign.center, style: text.headlineSmall),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: const Icon(Icons.category_outlined, size: 18),
              label: Text(item.category),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${item.price.toStringAsFixed(0)} SAR',
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(color: colors.primary),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(item.description, style: text.bodyMedium),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => onToggleFavourite(item),
            icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
            label: Text(
                isFavourite ? 'Remove from favourites' : 'Add to favourites'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _confirmDelete(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(color: colors.error),
            ),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete item'),
          ),
        ],
      ),
    );
  }
}
