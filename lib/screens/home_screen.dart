import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../navigation.dart';
import '../theme_switch.dart';
import '../widgets/app_drawer.dart';
import '../widgets/favourites_badge.dart';
import 'profile_screen.dart';
import 'registration_screen.dart';
import 'shop_screen.dart';

// Home screen from A1/A2. In A3 it is the first page of the app and it
// links to all the other screens.
class HomeScreen extends StatelessWidget {
  final ValueChanged<bool> onThemeChanged;

  // VERSION 1 (lifted state): Home does not use the callback itself,
  // it only passes it on to the next screens.
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  const HomeScreen({
    super.key,
    required this.onThemeChanged,
    required this.favourites,
    required this.onToggleFavourite,
  });

  // stack navigation: push a new page on top of Home (Back pops it)
  void _open(BuildContext context, WidgetBuilder builder) {
    Navigator.push(context, MaterialPageRoute(builder: builder));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final count = favourites.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          FavouritesBadge(
            count: count,
            onPressed: () => openPage(
              context,
              AppPage.favourites,
              onThemeChanged: onThemeChanged,
              favourites: favourites,
              onToggleFavourite: onToggleFavourite,
            ),
          ),
          ThemeSwitch(onChanged: onThemeChanged),
        ],
      ),
      drawer: AppDrawer(
        current: AppPage.home,
        onThemeChanged: onThemeChanged,
        favourites: favourites,
        onToggleFavourite: onToggleFavourite,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Welcome back!', style: text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Choose where you want to go',
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          _menuCard(
            context,
            icon: Icons.storefront,
            title: 'Shop',
            subtitle: 'Browse the ${catalogItems.length} products',
            onTap: () => _open(
              context,
              (_) => ShopScreen(
                onThemeChanged: onThemeChanged,
                favourites: favourites,
                onToggleFavourite: onToggleFavourite,
              ),
            ),
          ),
          _menuCard(
            context,
            icon: Icons.favorite,
            title: 'Favourites',
            subtitle: count == 0
                ? 'Nothing saved yet'
                : '$count saved ${count == 1 ? 'item' : 'items'}',
            onTap: () => _open(
              context,
              (_) => ShopScreen(
                initialTab: ShopScreen.favouritesTab,
                onThemeChanged: onThemeChanged,
                favourites: favourites,
                onToggleFavourite: onToggleFavourite,
              ),
            ),
          ),
          _menuCard(
            context,
            icon: Icons.person,
            title: 'My Profile',
            subtitle: 'See your information',
            onTap: () => _open(
              context,
              (_) => ProfileScreen(
                onThemeChanged: onThemeChanged,
                favourites: favourites,
                onToggleFavourite: onToggleFavourite,
              ),
            ),
          ),
          _menuCard(
            context,
            icon: Icons.app_registration,
            title: 'Registration',
            subtitle: 'Fill the registration form',
            onTap: () => _open(
              context,
              (_) => RegistrationScreen(
                onThemeChanged: onThemeChanged,
                favourites: favourites,
                onToggleFavourite: onToggleFavourite,
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _open(
              context,
              (_) => ShopScreen(
                onThemeChanged: onThemeChanged,
                favourites: favourites,
                onToggleFavourite: onToggleFavourite,
              ),
            ),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Start shopping'),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          child: Icon(icon),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.chevron_right, color: colors.primary),
        onTap: onTap,
      ),
    );
  }
}
