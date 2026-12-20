import 'package:flutter/material.dart';

import '../navigation.dart';
import '../theme_switch.dart';
import '../widgets/app_drawer.dart';
import '../widgets/favourites_badge.dart';

// Profile screen from A1 (restyled in A2, drawer added in A3)
class ProfileScreen extends StatelessWidget {
  final ValueChanged<bool> onThemeChanged;
  const ProfileScreen({super.key, required this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          FavouritesBadge(
            onPressed: () => openPage(context, AppPage.favourites,
                onThemeChanged: onThemeChanged),
          ),
          ThemeSwitch(onChanged: onThemeChanged),
        ],
      ),
      drawer:
          AppDrawer(current: AppPage.profile, onThemeChanged: onThemeChanged),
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
