import 'package:flutter/material.dart';

// small switch I put in the AppBar of every screen
class ThemeSwitch extends StatelessWidget {
  final ValueChanged<bool> onChanged;
  const ThemeSwitch({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // check what theme is showing now (works also when mode = system)
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(isDark ? Icons.dark_mode : Icons.light_mode),
        Switch(value: isDark, onChanged: onChanged),
      ],
    );
  }
}
