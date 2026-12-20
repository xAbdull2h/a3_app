import 'package:flutter/material.dart';
import '../theme_switch.dart';
import 'profile_screen.dart';
import 'registration_screen.dart';

// Home screen from A1, now restyled with theme values only
class HomeScreen extends StatelessWidget {
  final ValueChanged<bool> onThemeChanged;
  const HomeScreen({super.key, required this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [ThemeSwitch(onChanged: onThemeChanged)],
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
            icon: Icons.person,
            title: 'My Profile',
            subtitle: 'See your information',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreen(onThemeChanged: onThemeChanged),
              ),
            ),
          ),
          _menuCard(
            context,
            icon: Icons.app_registration,
            title: 'Registration',
            subtitle: 'Fill the registration form',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    RegistrationScreen(onThemeChanged: onThemeChanged),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    RegistrationScreen(onThemeChanged: onThemeChanged),
              ),
            ),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Register now'),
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
