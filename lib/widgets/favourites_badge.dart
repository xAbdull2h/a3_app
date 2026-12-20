import 'package:flutter/material.dart';

// Heart icon with the number of favourites on it.
// It is in the AppBar of every screen.
//
// VERSION 1: the count has to be given by the screen that uses it.
class FavouritesBadge extends StatelessWidget {
  final int count;

  // null = only show the number (used on the detail screen)
  final VoidCallback? onPressed;

  const FavouritesBadge({super.key, required this.count, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final icon = Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: Icon(count > 0 ? Icons.favorite : Icons.favorite_border),
    );

    if (onPressed == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Tooltip(message: 'Favourites', child: icon),
      );
    }

    return IconButton(
      tooltip: 'Favourites',
      onPressed: onPressed,
      icon: icon,
    );
  }
}
