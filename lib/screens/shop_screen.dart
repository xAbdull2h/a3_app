import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../navigation.dart';
import '../theme_switch.dart';
import '../widgets/app_drawer.dart';
import '../widgets/favourites_badge.dart';
import 'product_detail_screen.dart';

// The catalog from A1, now with 3 tabs: List, Grid and Favourites.
class ShopScreen extends StatefulWidget {
  static const int favouritesTab = 2;

  final int initialTab;
  final ValueChanged<bool> onThemeChanged;

  // VERSION 1 (lifted state): data comes down from MyApp,
  // changes go up with the callback.
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  const ShopScreen({
    super.key,
    this.initialTab = 0,
    required this.onThemeChanged,
    required this.favourites,
    required this.onToggleFavourite,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  // The products shown on this screen. Only this screen uses this list,
  // so it is normal local state (not shared).
  final List<CatalogItem> _items = List.of(catalogItems);

  // Opens the detail screen and WAITS for its answer.
  // The selected item is passed forward through the constructor.
  Future<void> _openDetail(CatalogItem item) async {
    final bool? deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          item: item,
          favourites: widget.favourites,
          onToggleFavourite: widget.onToggleFavourite,
        ),
      ),
    );

    // the screen can be closed while we were waiting
    if (!mounted) return;

    // true = the user confirmed "Delete this item?" in the dialog
    if (deleted == true) {
      setState(() {
        _items.remove(item);
      });
      // a deleted product can not stay in the favourites
      if (widget.favourites.contains(item)) {
        widget.onToggleFavourite(item);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.name} was deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.favourites.length;

    return DefaultTabController(
      length: 3,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Shop'),
          actions: [
            // Builder gives a context that is under the DefaultTabController
            Builder(
              builder: (context) => FavouritesBadge(
                count: count,
                onPressed: () => DefaultTabController.of(context)
                    .animateTo(ShopScreen.favouritesTab),
              ),
            ),
            ThemeSwitch(onChanged: widget.onThemeChanged),
          ],
          bottom: TabBar(
            tabs: [
              const Tab(icon: Icon(Icons.view_list), text: 'List'),
              const Tab(icon: Icon(Icons.grid_view), text: 'Grid'),
              Tab(
                icon: Badge.count(
                  count: count,
                  isLabelVisible: count > 0,
                  child: const Icon(Icons.favorite),
                ),
                text: 'Favourites',
              ),
            ],
          ),
        ),
        drawer: AppDrawer(
          current: AppPage.shop,
          onThemeChanged: widget.onThemeChanged,
          favourites: widget.favourites,
          onToggleFavourite: widget.onToggleFavourite,
        ),
        body: TabBarView(
          children: [
            _buildList(),
            _buildGrid(),
            _buildFavourites(),
          ],
        ),
      ),
    );
  }

  // ---- Tab 1: ListView.builder (from A1) ----
  Widget _buildList() {
    if (_items.isEmpty) {
      return _emptyMessage(Icons.inventory_2_outlined, 'No products left',
          'Open the Shop again from the drawer to reload them.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _items.length,
      itemBuilder: (context, index) => _productTile(_items[index]),
    );
  }

  // ---- Tab 2: the same data in a GridView (from A1) ----
  Widget _buildGrid() {
    if (_items.isEmpty) {
      return _emptyMessage(Icons.inventory_2_outlined, 'No products left',
          'Open the Shop again from the drawer to reload them.');
    }
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return GridView.extent(
      maxCrossAxisExtent: 200,
      padding: const EdgeInsets.all(8),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: _items.map((item) {
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openDetail(item),
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 40, color: colors.primary),
                        const SizedBox(height: 8),
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall,
                        ),
                        Text(
                          '${item.price.toStringAsFixed(0)} SAR',
                          style: text.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(top: 0, right: 0, child: _heartButton(item)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---- Tab 3: Favourites (shows the shared favourites list) ----
  Widget _buildFavourites() {
    final favourites = widget.favourites;
    if (favourites.isEmpty) {
      return _emptyMessage(Icons.favorite_border, 'No favourites yet',
          'Tap the heart on a product to save it here.');
    }

    final total = favourites.fold<double>(0, (sum, item) => sum + item.price);
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Text(
            '${favourites.length} saved, total ${total.toStringAsFixed(0)} SAR',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        ...favourites.map(_productTile),
      ],
    );
  }

  Widget _productTile(CatalogItem item) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Icon(item.icon),
        ),
        title: Text(item.name),
        subtitle: Text(
            '${item.category} - ${item.price.toStringAsFixed(0)} SAR'),
        trailing: _heartButton(item),
        onTap: () => _openDetail(item),
      ),
    );
  }

  Widget _heartButton(CatalogItem item) {
    final isFavourite = widget.favourites.contains(item);
    return IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_border,
        color: isFavourite ? Theme.of(context).colorScheme.error : null,
      ),
      onPressed: () => widget.onToggleFavourite(item),
    );
  }

  Widget _emptyMessage(IconData icon, String title, String message) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: colors.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(title, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
