import 'package:flutter/material.dart';
import '../theme_switch.dart';

// Profile screen from A1 (restyled)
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
        actions: [ThemeSwitch(onChanged: onThemeChanged)],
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
              Card(
                child: Column(
                  children: const [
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
