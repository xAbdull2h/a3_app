import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../navigation.dart';
import '../theme_switch.dart';
import '../widgets/app_drawer.dart';
import '../widgets/favourites_badge.dart';

// Profile screen from A1 (restyled in A2, drawer added in A3)
class ProfileScreen extends StatelessWidget {
  final ValueChanged<bool> onThemeChanged;

  // VERSION 1 (lifted state): this screen does not use the favourites,
  // but it still needs them for the drawer and the badge.
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  const ProfileScreen({
    super.key,
    required this.onThemeChanged,
    required this.favourites,
    required this.onToggleFavourite,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          FavouritesBadge(
            count: favourites.length,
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
        current: AppPage.profile,
        onThemeChanged: onThemeChanged,
        favourites: favourites,
        onToggleFavourite: onToggleFavourite,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: colors.secondaryContainer,
                child: Icon(Icons.person,
                    size: 50, color: colors.onSecondaryContainer),
              ),
              const SizedBox(height: 12),
              Text('Student Name', style: text.titleLarge),
              Text('Computer Science',
                  style: text.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant)),
              const SizedBox(height: 20),
              const Card(
                child: Column(
                  children: [
                    ListTile(
                        leading: Icon(Icons.email),
                        title: Text('student@email.com')),
                    ListTile(
                        leading: Icon(Icons.phone),
                        title: Text('0500000000')),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
