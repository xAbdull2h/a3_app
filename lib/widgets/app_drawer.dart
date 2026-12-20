import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../navigation.dart';
import '../screens/shop_screen.dart';

// The drawer of the app. It is its own widget so every top-level screen
// can use the same one: drawer: AppDrawer(current: AppPage.xxx, ...)
//
// VERSION 1: the drawer needs the favourites list (for the counter) and
// the callback (to pass it on to the next screen).
class AppDrawer extends StatelessWidget {
  final AppPage current;
  final ValueChanged<bool> onThemeChanged;
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  const AppDrawer({
    super.key,
    required this.current,
    required this.onThemeChanged,
    required this.favourites,
    required this.onToggleFavourite,
  });

  void _go(BuildContext context, AppPage page) {
    // Shop and Favourites are two tabs of the same screen.
    // If we are already on that screen we only switch the tab.
    final tabs = DefaultTabController.maybeOf(context);

    Navigator.pop(context); // close the drawer first

    if (current == AppPage.shop &&
        tabs != null &&
        (page == AppPage.shop || page == AppPage.favourites)) {
      tabs.animateTo(
          page == AppPage.favourites ? ShopScreen.favouritesTab : 0);
      return;
    }
    if (page == current) return;

    openPage(
      context,
      page,
      onThemeChanged: onThemeChanged,
      favourites: favourites,
      onToggleFavourite: onToggleFavourite,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final count = favourites.length;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colors.primaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: const Icon(Icons.storefront, size: 30),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tech Store',
                  style: text.titleLarge
                      ?.copyWith(color: colors.onPrimaryContainer),
                ),
                Text(
                  'Assignment 3 - Navigation and State',
                  style: text.bodySmall
                      ?.copyWith(color: colors.onPrimaryContainer),
                ),
              ],
            ),
          ),
          _item(context, AppPage.home, Icons.home_outlined, 'Home'),
          _item(context, AppPage.shop, Icons.storefront_outlined, 'Shop'),
          _item(
            context,
            AppPage.favourites,
            Icons.favorite_border,
            'Favourites',
            trailing: Badge.count(count: count, isLabelVisible: count > 0),
          ),
          _item(context, AppPage.profile, Icons.person_outline, 'My Profile'),
          _item(context, AppPage.registration, Icons.app_registration,
              'Registration'),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    AppPage page,
    IconData icon,
    String title, {
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: trailing,
      selected: page == current,
      onTap: () => _go(context, page),
    );
  }
}
